import 'package:platepal/core/error/app_logger.dart';

/// Merkt sich die Meldungen je Stufe.
class RecordingLogger implements AppLogger {
  final infos = <String>[];
  final warnings = <String>[];
  final errors = <String>[];

  @override
  void info(String message) => infos.add(message);

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      warnings.add(message);

  @override
  void error(String message, Object error, [StackTrace? stackTrace]) =>
      errors.add(message);
}
