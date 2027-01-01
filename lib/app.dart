import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/l10n/somali_fallback_localizations.dart';
import 'core/l10n/strings.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_screen.dart';

/// Login ma jiro: app-ku si toos ah ayuu xulashada u furaa (FR-01).
class QuranCompletionApp extends StatelessWidget {
  const QuranCompletionApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: S.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        locale: somaliLocale,
        supportedLocales: const [somaliLocale],
        localizationsDelegates: const [
          ...somaliFallbackDelegates,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: const HomeScreen(),
      );
}
