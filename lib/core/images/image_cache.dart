import 'dart:io';

import 'package:path/path.dart' as p;

/// Bilddateien eines Kontos auf dem Gerät, nach letzter Nutzung begrenzt.
class ImageFileCache {
  ImageFileCache(this._root, {required this.limitBytes});

  final Directory _root;
  final int limitBytes;

  /// Belegter Platz; `null`, bis einmal gezählt wurde.
  int? _bytes;

  /// [name] ist der Storage-Pfad ohne `users/{uid}/`.
  File file(String name) => File(p.join(_root.path, name));

  /// Merkt die Nutzung für [trim].
  Future<void> touch(File file) => file.setLastModified(DateTime.now());

  Future<void> delete(String name) async {
    final target = file(name);
    if (!target.existsSync()) return;
    final size = await target.length();
    await target.delete();
    if (_bytes case final bytes?) _bytes = bytes - size;
  }

  /// Zählt [added] mit und löscht über der Grenze die am längsten nicht
  /// genutzten Dateien, bis wieder ein Zehntel frei ist. [keep] schützt
  /// Dateien, die es nur auf diesem Gerät gibt.
  Future<void> trim({
    required List<File> added,
    required bool Function(String name) keep,
  }) async {
    if (_bytes case final bytes?) {
      var next = bytes;
      for (final file in added) {
        next += await file.length();
      }
      _bytes = next;
      if (next <= limitBytes) return;
    }

    final files = <(File, FileStat)>[
      if (_root.existsSync())
        await for (final entity in _root.list(recursive: true))
          if (entity is File) (entity, entity.statSync()),
    ]..sort((a, b) => a.$2.modified.compareTo(b.$2.modified));
    var total = files.fold(0, (sum, file) => sum + file.$2.size);
    if (total > limitBytes) {
      for (final (file, stat) in files) {
        if (total <= limitBytes * 0.9) break;
        final name = p.posix.joinAll(
          p.split(p.relative(file.path, from: _root.path)),
        );
        if (keep(name)) continue;
        await file.delete();
        total -= stat.size;
      }
    }
    _bytes = total;
  }

  Future<void> clear() async {
    _bytes = null;
    if (_root.existsSync()) await _root.delete(recursive: true);
  }
}
