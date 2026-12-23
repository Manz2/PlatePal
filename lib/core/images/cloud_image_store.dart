import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../error/app_logger.dart';
import '../error/failure.dart';
import 'image_cache.dart';
import 'image_compressor.dart';
import 'image_store.dart';
import 'remote_images.dart';
import 'stored_image.dart';
import 'upload_queue.dart';

/// Pause vor dem nächsten Versuch: 5 s, 10 s, 20 s … höchstens 10 Minuten.
Duration uploadBackoff(int attempt) =>
    Duration(seconds: attempt >= 7 ? 600 : 5 * (1 << attempt));

/// [ImageStore] eines Kontos: Dateien unter `{Wurzel}/{uid}/files`,
/// Warteschlange in `{Wurzel}/{uid}/uploads.json`.
final class CloudImageStore implements ImageStore {
  CloudImageStore({
    required this.uid,
    required this._directory,
    required this._compressor,
    required this._remote,
    required this._logger,
    this._newId = newImageId,
    this._backoff = uploadBackoff,
    this._cacheLimitBytes = 300 * 1024 * 1024,
  });

  final String uid;
  final Future<Directory> Function() _directory;
  final ImageCompressor _compressor;
  final RemoteImages _remote;
  final AppLogger _logger;
  final String Function() _newId;
  final Duration Function(int attempt) _backoff;
  final int _cacheLimitBytes;

  /// So oft muss der Server ein Bild ablehnen, bis es aus der Warteschlange
  /// fällt. Ein einzelnes Nein kann an einem abgelaufenen Token liegen.
  static const maxRejections = 3;

  static final _folders = RegExp(r'^(profile|recipes/[^/]+)$');

  late final Future<({UploadQueue queue, ImageFileCache cache})> _ready =
      _open();
  final _changes = StreamController<Set<String>>.broadcast();
  final _files = <String, Future<File>>{};
  final _rejections = <String, int>{};

  /// Dateien, die gerade entstehen und noch nicht in der Warteschlange stehen.
  /// Das Aufräumen darf sie nicht löschen.
  final _writing = <String>{};
  Future<void>? _running;
  Timer? _retry;
  var _attempt = 0;

  /// Steigt beim Leeren, damit laufende Arbeit nichts zurückschreibt.
  var _session = 0;
  var _disposed = false;

  String get _prefix => 'users/$uid/';

  @override
  Future<StoredImage> add({required String localPath, required String folder}) {
    if (!_folders.hasMatch(folder)) {
      throw ArgumentError.value(folder, 'folder', 'recipes/{id} oder profile');
    }
    return _guard(() async {
      final (:queue, :cache) = await _ready;
      final session = _session;
      final base = '$_prefix$folder/${_newId()}';
      final thumbOnly = folder == 'profile';
      final image = StoredImage(
        path: '$base.jpg',
        thumbPath: thumbOnly ? '$base.jpg' : '${base}_thumb.jpg',
      );
      // Die Vorschau zuerst: Sie ist klein und reicht für Listen.
      final edges = {
        image.thumbPath: thumbMaxEdge,
        if (!thumbOnly) image.path: imageMaxEdge,
      };
      _writing.addAll(edges.keys);
      try {
        for (final MapEntry(key: path, value: edge) in edges.entries) {
          final target = cache.file(_name(path));
          await target.parent.create(recursive: true);
          await _compressor.compress(
            source: localPath,
            target: target.path,
            maxEdge: edge,
          );
        }
        if (_isOver(session)) throw const Failure.permission();
        await queue.addAll(edges.keys);
      } on Object {
        for (final path in edges.keys) {
          await cache.delete(_name(path));
        }
        rethrow;
      } finally {
        _writing.removeAll(edges.keys);
      }
      _notify(queue);
      unawaited(
        _trim([for (final path in edges.keys) cache.file(_name(path))]),
      );
      unawaited(_run());
      return image;
    });
  }

  @override
  Future<File> file(String path) =>
      // Gleichzeitige Anfragen nach demselben Bild teilen sich den Download.
      _files[path] ??= _guard(() => _resolve(path)).whenComplete(() {
        unawaited(_files.remove(path));
      });

  Future<File> _resolve(String path) async {
    final name = _name(path);
    final (queue: _, :cache) = await _ready;
    final session = _session;
    final target = cache.file(name);
    if (target.existsSync()) {
      await cache.touch(target);
      return target;
    }

    await target.parent.create(recursive: true);
    final partial = File('${target.path}.part');
    _writing.add('$path.part');
    try {
      await _remote.download(path, partial);
      if (_isOver(session)) throw const Failure.permission();
      await partial.rename(target.path);
    } on Object {
      if (partial.existsSync()) await partial.delete();
      rethrow;
    } finally {
      _writing.remove('$path.part');
    }
    unawaited(_trim([target]));
    return target;
  }

  @override
  Stream<Set<String>> watchPending() => Stream.multi((listener) {
    final subscription = _changes.stream.listen(
      listener.add,
      onDone: listener.close,
    );
    listener.onCancel = subscription.cancel;
    unawaited(
      _ready.then(
        (opened) {
          if (!listener.isClosed) listener.add(opened.queue.paths);
        },
        onError: (Object error, StackTrace stack) {
          if (!listener.isClosed) listener.addError(_failure(error, stack));
        },
      ),
    );
  });

  @override
  Future<void> discard(StoredImage image) => _guard(() async {
    final (:queue, :cache) = await _ready;
    for (final path in {image.path, image.thumbPath}) {
      final name = _name(path);
      final wasPending = await queue.remove(path);
      await cache.delete(name);
      // Läuft der Upload gerade, löscht [_upload] danach auf dem Server.
      if (!wasPending) unawaited(_deleteRemote(path));
    }
    _notify(queue);
  });

  @override
  Future<void> resume() {
    _attempt = 0;
    return _run();
  }

  @override
  Future<void> clear() => _guard(() async {
    _session++;
    _retry?.cancel();
    final (:queue, :cache) = await _ready;
    await queue.clear();
    await cache.clear();
    _notify(queue);
  });

  /// Beendet Wiederholungen; die Warteschlange bleibt für das nächste Mal.
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    unawaited(_changes.close());
  }

  Future<({UploadQueue queue, ImageFileCache cache})> _open() async {
    final account = p.join((await _directory()).path, uid);
    final queue = UploadQueue(File(p.join(account, 'uploads.json')));
    try {
      await queue.load();
    } on FormatException catch (error, stack) {
      _logger.error('Warteschlange der Bilder unlesbar', error, stack);
    }
    return (
      queue: queue,
      cache: ImageFileCache(
        Directory(p.join(account, 'files')),
        limitBytes: _cacheLimitBytes,
      ),
    );
  }

  Future<void> _run() => _running ??= _uploadAll().whenComplete(() {
    _running = null;
  });

  Future<void> _uploadAll() async {
    _retry?.cancel();
    try {
      final (:queue, cache: _) = await _ready;
      final tried = <String>{};
      while (!_disposed) {
        final path = queue.paths.difference(tried).firstOrNull;
        if (path == null) break;
        tried.add(path);
        if (!await _upload(path)) break;
      }
      if (queue.paths.isEmpty || _disposed) return;
      _retry?.cancel();
      _retry = Timer(_backoff(_attempt++), () => unawaited(_run()));
    } on Object catch (error, stack) {
      _logger.error('Warteschlange der Bilder angehalten', error, stack);
    }
  }

  /// `false` beendet den Durchlauf: kein Netz oder Sitzung vorbei.
  Future<bool> _upload(String path) async {
    final (:queue, :cache) = await _ready;
    final session = _session;
    final file = cache.file(_name(path));
    if (!file.existsSync()) {
      _logger.error('Bild für den Upload fehlt', const Failure.notFound());
      await queue.remove(path);
      _notify(queue);
      return true;
    }

    try {
      await _remote.upload(path, file);
    } on Failure catch (failure, stack) {
      if (_isOver(session) || failure is NetworkFailure) return false;
      if (failure is! PermissionFailure) {
        _logger.warning('Bild nicht hochgeladen', failure, stack);
        return true;
      }
      final rejections = (_rejections[path] ?? 0) + 1;
      _rejections[path] = rejections;
      if (rejections < maxRejections) return true;
      _logger.error('Bild vom Server abgelehnt', failure, stack);
    }

    if (_isOver(session)) return false;
    _rejections.remove(path);
    if (await queue.remove(path)) {
      _attempt = 0;
      _notify(queue);
    } else {
      // Während des Uploads verworfen.
      unawaited(_deleteRemote(path));
    }
    return true;
  }

  Future<void> _deleteRemote(String path) async {
    try {
      await _remote.delete(path);
    } on NotFoundFailure {
      _logger.info('Verworfenes Bild war schon gelöscht');
    } on Failure catch (failure, stack) {
      _logger.warning('Verworfenes Bild nicht gelöscht', failure, stack);
    }
  }

  Future<void> _trim(List<File> added) async {
    try {
      final (:queue, :cache) = await _ready;
      await cache.trim(
        added: added,
        keep: (name) =>
            queue.contains('$_prefix$name') ||
            _writing.contains('$_prefix$name'),
      );
    } on FileSystemException catch (error, stack) {
      _logger.warning('Bilder nicht aufgeräumt', error, stack);
    }
  }

  /// Dateiname zu einem Storage-Pfad. Fremde Konten sind tabu.
  String _name(String path) {
    if (!path.startsWith(_prefix) || p.posix.normalize(path) != path) {
      throw const Failure.permission();
    }
    return path.substring(_prefix.length);
  }

  bool _isOver(int session) => _disposed || session != _session;

  void _notify(UploadQueue queue) {
    if (!_changes.isClosed) _changes.add(queue.paths);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Object catch (error, stack) {
      Error.throwWithStackTrace(_failure(error, stack), stack);
    }
  }

  Failure _failure(Object error, StackTrace stack) =>
      error is Failure ? error : Failure.unexpected(error, stack);
}
