import 'dart:convert';
import 'dart:io';

/// Storage-Pfade, die auf den Upload warten, dauerhaft in einer JSON-Datei.
class UploadQueue {
  UploadQueue(this._file);

  final File _file;
  final _paths = <String>{};
  Future<void> _lastSave = Future.value();

  Set<String> get paths => Set.unmodifiable({..._paths});

  bool contains(String path) => _paths.contains(path);

  /// Wirft [FormatException], wenn die Datei unlesbar ist.
  Future<void> load() async {
    if (!_file.existsSync()) return;
    final json = jsonDecode(await _file.readAsString());
    if (json is! List) throw const FormatException('Liste erwartet');
    _paths.addAll(json.whereType<String>());
  }

  /// Endet erst, wenn die Pfade einen Neustart überstehen.
  Future<void> addAll(Iterable<String> paths) async {
    _paths.addAll(paths);
    try {
      await _save();
    } on Object {
      _paths.removeAll(paths);
      rethrow;
    }
  }

  /// `false`, wenn [path] nicht gewartet hat.
  Future<bool> remove(String path) async {
    if (!_paths.remove(path)) return false;
    await _save();
    return true;
  }

  Future<void> clear() {
    _paths.clear();
    return _save();
  }

  Future<void> _save() {
    final content = jsonEncode([..._paths]);
    final saved = _lastSave.then((_) => _write(content));
    // Der Fehler geht an den Aufrufer; das nächste Speichern läuft trotzdem.
    _lastSave = saved.then((_) {}, onError: (_) {});
    return saved;
  }

  /// Umbenennen ist atomar: Ein Absturz hinterlässt nie eine halbe Datei.
  Future<void> _write(String content) async {
    await _file.parent.create(recursive: true);
    final temporary = File('${_file.path}.tmp');
    await temporary.writeAsString(content, flush: true);
    await temporary.rename(_file.path);
  }
}
