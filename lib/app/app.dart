import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/settings/device_settings.dart';
import '../l10n/app_localizations.dart';
import 'crashlytics_user.dart';
import 'image_sync.dart';
import 'router.dart';
import 'theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(crashlyticsUserSyncProvider)
      ..watch(imageUploadsProvider);
    return PlatePalApp(router: ref.watch(routerProvider));
  }
}

/// Die App ohne Firebase-Anbindung; Tests setzen einen eigenen Router ein.
class PlatePalApp extends ConsumerWidget {
  const PlatePalApp({required this.router, super.key});

  final RouterConfig<Object> router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (appearance, language) = ref.watch(
      deviceSettingsProvider.select(
        (settings) => (settings.appearance, settings.language),
      ),
    );
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: AppTheme.modeFor(appearance),
      locale: switch (language) {
        AppLanguage.system => null,
        AppLanguage.de => const Locale('de'),
        AppLanguage.en => const Locale('en'),
      },
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
