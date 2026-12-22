import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/failure.dart';
import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/app_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/notice.dart';
import '../../auth/presentation/auth_error_message.dart';
import '../application/account_actions.dart';
import '../application/app_version.dart';
import '../application/profile_actions.dart';
import '../application/user_profile_providers.dart';
import '../domain/user_profile.dart';
import 'delete_account_sheet.dart';
import 'font_size_card.dart';
import 'profile_avatar.dart';
import 'profile_row.dart';
import 'profile_sheets.dart';

/// Profil: Bild, Name, Geräte-Einstellungen und Konto.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// Bleibt sichtbar, während das Abmelden die Listener schließt.
  UserProfile? _profile;
  var _signingOut = false;
  Failure? _signOutFailure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final profile = ref.watch(userProfileProvider);
    _profile = profile.value ?? _profile;
    final actions = ref.watch(profileActionsProvider);
    final accountBusy = ref.watch(accountActionsProvider);
    final settings = ref.watch(deviceSettingsProvider);
    final version = ref.watch(appVersionProvider).value;

    return ColorPage(
      tone: palette.skyPage,
      child: ScrollableFill(
        bottomInset: ScrollableFill.navBarInset,
        top: Padding(
          padding: const EdgeInsets.fromLTRB(24, 17, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                profile: _profile,
                busy: actions.addingPhoto,
                onPhoto: () => unawaited(_changePhoto()),
                onName: () => unawaited(_rename()),
              ),
              if (profile.hasError)
                _Spaced(
                  child: Notice(message: _failureText(l10n, profile.error)),
                ),
              if (actions.problem case final problem?)
                _Spaced(
                  child: Notice(
                    message: switch (problem) {
                      ProfileProblem.photo => l10n.editorPhotoFailed,
                      ProfileProblem.save => l10n.errorSaveFailed,
                    },
                  ),
                ),
              const SizedBox(height: 32),
              _SectionTitle(l10n.profileFontSize),
              FontSizeCard(
                value: settings.recipeFontSize,
                onChanged: ref
                    .read(deviceSettingsProvider.notifier)
                    .setRecipeFontSize,
              ),
              const SizedBox(height: 24),
              _SectionTitle(l10n.profileAppearance),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (appearance, label) in [
                    (Appearance.light, l10n.profileLight),
                    (Appearance.dark, l10n.profileDark),
                    (Appearance.system, l10n.profileSystem),
                  ])
                    ChoicePill(
                      label: label,
                      selected: settings.appearance == appearance,
                      onPressed: () => ref
                          .read(deviceSettingsProvider.notifier)
                          .setAppearance(appearance),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              ProfileRow(
                icon: AppIcons.globe,
                label: l10n.profileLanguage,
                value: languageName(l10n, settings.language),
                onTap: () => unawaited(_chooseLanguage()),
              ),
              ProfileRow(
                icon: AppIcons.signOut,
                label: l10n.profileSignOut,
                busy: _signingOut,
                onTap: accountBusy ? null : () => unawaited(_signOut()),
              ),
              ProfileRow(
                icon: AppIcons.trash,
                label: l10n.profileDeleteAccount,
                color: palette.skyDanger,
                onTap: accountBusy
                    ? null
                    : () => unawaited(showDeleteAccountSheet(context)),
              ),
              if (_signOutFailure case final failure?)
                _Spaced(child: Notice(message: _failureText(l10n, failure))),
              const SizedBox(height: 18),
              Text(
                l10n.profileShareHint,
                style: const TextStyle(fontSize: 17, height: 1.35),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                children: [
                  if (version != null)
                    Text(l10n.profileVersion(version), style: AppText.label),
                  LinkButton(
                    label: l10n.profileLicenses,
                    onPressed: () => showLicensePage(
                      context: context,
                      useRootNavigator: true,
                      applicationName: l10n.appTitle,
                      applicationVersion: version,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _failureText(AppLocalizations l10n, Object? failure) =>
      failure == null ? l10n.errorUnexpected : authErrorMessage(l10n, failure);

  Future<void> _changePhoto() async {
    final choice = await showPhotoSheet(
      context,
      hasPhoto: _profile?.photoPath != null,
    );
    if (choice == null || !mounted) return;
    final actions = ref.read(profileActionsProvider.notifier);
    switch (choice) {
      case PhotoChoice.camera:
        await actions.changePhoto(PhotoSource.camera);
      case PhotoChoice.gallery:
        await actions.changePhoto(PhotoSource.gallery);
      case PhotoChoice.remove:
        actions.removePhoto();
    }
  }

  Future<void> _rename() async {
    final name = await showNameSheet(context, _profile?.displayName ?? '');
    if (name == null || !mounted) return;
    ref.read(profileActionsProvider.notifier).rename(name);
  }

  Future<void> _chooseLanguage() async {
    final language = await showLanguageSheet(
      context,
      ref.read(deviceSettingsProvider).language,
    );
    if (language == null || !mounted) return;
    await ref.read(deviceSettingsProvider.notifier).setLanguage(language);
  }

  Future<void> _signOut({bool force = false}) async {
    setState(() {
      _signingOut = true;
      _signOutFailure = null;
    });
    final result = await ref
        .read(accountActionsProvider.notifier)
        .signOut(force: force);
    if (!mounted) return;
    setState(() {
      _signingOut = false;
      _signOutFailure = result.failure;
    });
    if (result.status != SignOutStatus.unsynced) return;
    if (await showUnsyncedSheet(context) && mounted) {
      await _signOut(force: true);
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.profile,
    required this.busy,
    required this.onPhoto,
    required this.onName,
  });

  /// `null`, solange es lädt.
  final UserProfile? profile;
  final bool busy;
  final VoidCallback onPhoto;
  final VoidCallback onName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = this.profile;
    return Row(
      spacing: 18,
      children: [
        ProfileAvatar(
          name: profile?.displayName ?? '',
          photoPath: profile?.photoPath,
          busy: busy,
          onTap: profile == null ? null : onPhoto,
        ),
        Expanded(
          child: profile == null
              ? Text(l10n.loading, style: AppText.section())
              : Semantics(
                  header: true,
                  button: true,
                  onTapHint: l10n.profileChangeName,
                  child: InkWell(
                    onTap: onName,
                    borderRadius: BorderRadius.circular(16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        heightFactor: 1,
                        child: Text(
                          profile.displayName,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title(),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _Spaced extends StatelessWidget {
  const _Spaced({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: 16), child: child);
}
