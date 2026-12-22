import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';

/// Zurück zur Anmeldung.
void backToLogin(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(Routes.login);

/// Grüne Unterseite der Anmeldung mit Zurück-Knopf über dem Formular.
class AuthFormPage extends StatelessWidget {
  const AuthFormPage({required this.children, this.spacing = 18, super.key});

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => ColorPage(
    tone: AppPalette.spinach,
    child: ScrollableFill(
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 9, 20, 26),
            child: Align(
              alignment: Alignment.centerLeft,
              child: RoundIconButton(
                icon: AppIcons.back,
                label: AppLocalizations.of(context).authToLogin,
                background: AppPalette.white,
                color: AppPalette.ink,
                onPressed: () => backToLogin(context),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing,
              children: children,
            ),
          ),
        ],
      ),
    ),
  );
}
