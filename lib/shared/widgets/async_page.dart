import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/error/failure.dart';
import '../../l10n/app_localizations.dart';
import '../app_palette.dart';
import 'app_icon.dart';
import 'buttons.dart';
import 'message_page.dart';

/// Seite zu einem einzelnen Eintrag mit den Zuständen „lädt“, „nicht
/// gefunden“ (Wert `null`), „Fehler“ und Daten. Vorhandene Daten bleiben
/// stehen, auch wenn das Nachladen scheitert.
class AsyncPage<T extends Object> extends StatelessWidget {
  const AsyncPage({
    required this.value,
    required this.tone,
    required this.notFoundMessage,
    required this.notFoundAction,
    required this.onNotFoundAction,
    required this.onBack,
    required this.onRetry,
    required this.builder,
    this.actionStyle = PillStyle.mustard,
    super.key,
  });

  final AsyncValue<T?> value;
  final Tone tone;
  final String notFoundMessage;
  final String notFoundAction;
  final VoidCallback onNotFoundAction;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final PillStyle actionStyle;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (value.value case final data?) return builder(data);
    final (icon, message, action, onAction) = switch (value) {
      AsyncValue(isLoading: true) => (AppIcons.plate, l10n.loading, null, null),
      AsyncError(:final error) => (
        error is NetworkFailure ? AppIcons.offline : AppIcons.plate,
        error is NetworkFailure ? l10n.errorNetwork : l10n.errorUnexpected,
        l10n.retry,
        onRetry,
      ),
      _ => (AppIcons.plate, notFoundMessage, notFoundAction, onNotFoundAction),
    };
    return MessagePage(
      tone: tone,
      icon: icon,
      message: message,
      backLabel: l10n.back,
      onBack: onBack,
      actionLabel: action,
      onAction: onAction,
      actionStyle: actionStyle,
    );
  }
}
