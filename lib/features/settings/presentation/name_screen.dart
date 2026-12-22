import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/app_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/notice.dart';
import '../../../shared/widgets/pill_field.dart';
import '../../../shared/widgets/plate.dart';
import '../application/name_submission.dart';
import '../domain/user_profile.dart';

/// Name beim ersten Login.
class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  late final _name = TextEditingController(
    text: ref.read(nameSubmissionProvider)?.name,
  );
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    setState(
      () => _error = name.isEmpty
          ? AppLocalizations.of(context).nameRequired
          : null,
    );
    if (name.isEmpty) return;
    FocusScope.of(context).unfocus();
    ref.read(nameSubmissionProvider.notifier).submit(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = ref.watch(nameSubmissionProvider)?.failure;

    return ColorPage(
      tone: AppPalette.of(context).skyPage,
      child: ScrollableFill(
        bottomInset: 16,
        top: Padding(
          padding: const EdgeInsets.fromLTRB(24, 49, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.nameTitle,
                  style: AppText.title(48),
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.15),
                ),
              ),
              Text(
                l10n.nameIntro,
                style: const TextStyle(fontSize: 19, height: 1.35),
              ),
              Center(child: _Initial(name: _name)),
              if (failure != null)
                Notice(
                  title: l10n.authErrorTitle,
                  message: switch (failure) {
                    NetworkFailure() => l10n.errorNetwork,
                    PermissionFailure() => l10n.errorPermission,
                    _ => l10n.errorSaveFailed,
                  },
                ),
              PillField(
                label: l10n.nameLabel,
                controller: _name,
                error: _error,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _submit(),
                onColor: true,
                maxLength: UserProfile.maxNameLength,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.name],
              ),
            ],
          ),
        ),
        bottom: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: PillButton(label: l10n.nameContinue, onPressed: _submit),
        ),
      ),
    );
  }
}

/// Vorschau-Kreis mit dem Anfangsbuchstaben der Eingabe.
class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final TextEditingController name;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Plate(
      size: 190,
      rim: 12,
      child: ColoredBox(
        color: AppPalette.tomato.background,
        child: Center(
          child: DefaultTextStyle.merge(
            style: TextStyle(color: AppPalette.tomato.foreground),
            child: ValueListenableBuilder(
              valueListenable: name,
              builder: (context, value, _) {
                final initial = value.text.trim().characters.take(1);
                return initial.isEmpty
                    ? AppIcon(
                        AppIcons.profile,
                        size: 80,
                        color: AppPalette.tomato.foreground,
                      )
                    : Text(
                        initial.toString().toUpperCase(),
                        style: AppText.title(88),
                        textScaler: TextScaler.noScaling,
                      );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
