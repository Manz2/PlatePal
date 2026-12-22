import '../l10n/app_localizations.dart';

/// Dauer in Worten, etwa „1 Stunde 30 Minuten“.
String durationText(AppLocalizations l10n, Duration duration) => [
  if (duration.inHours > 0) l10n.hours(duration.inHours),
  if (duration.inMinutes % 60 > 0) l10n.minutes(duration.inMinutes % 60),
  if (duration.inSeconds % 60 > 0) l10n.seconds(duration.inSeconds % 60),
].join(' ');

/// Restzeit eines Timers: „9:05“ oder „1:09:05“.
String countdownText(Duration duration) {
  String two(int value) => value.toString().padLeft(2, '0');
  final minutes = duration.inMinutes % 60;
  final seconds = two(duration.inSeconds % 60);
  return duration.inHours > 0
      ? '${duration.inHours}:${two(minutes)}:$seconds'
      : '$minutes:$seconds';
}
