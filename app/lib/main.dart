import 'package:flutter/material.dart';

import 'openclaw/remote_theme.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/l10n.dart';
import 'openclaw/backend_home.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'state/settings_state.dart';
import 'ui/common/third_party_licenses.dart';
import 'ui/settings/font_licenses.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerThirdPartyLicenses();
  registerFontLicenses();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Claw-Go'], await rootBundle.loadString('assets/openclaw/LICENSE'));
  });
  runApp(const ProviderScope(child: OpenClawApp()));
}

class OpenClawApp extends ConsumerWidget {
  const OpenClawApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:light, :dark) = ref.watch(remoteThemesProvider);
    final chosen = ref.watch(settingsProvider.select((s) => s.language));
    final locale = AppLocale.resolve(
      chosen == null ? null : Locale(chosen),
      WidgetsBinding.instance.platformDispatcher.locales,
    );
    AppLocale.use(locale);
    return MaterialApp(
      title: 'Claw-Go',
      debugShowCheckedModeBanner: false,
      themeAnimationStyle: AnimationStyle.noAnimation,
      theme: light,
      darkTheme: dark,
      themeMode: ref.watch(settingsProvider.select((s) => s.themeMode)),
      locale: locale,
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocale.supported,
      home: const BackendHome(),
    );
  }
}
