import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/constants/app_strings.dart';
import 'core/providers/settings_provider.dart';
import 'core/theme/app_theme.dart';

class WortschatzApp extends ConsumerWidget {
  final GoRouter router;
  const WortschatzApp({super.key, required this.router});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings.of(settings.language);

    return MaterialApp.router(
      title: 'Wortschatz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.flutterThemeMode,
      routerConfig: router,
      locale: settings.locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'TN'),
        Locale('ar'),
        Locale('en'),
        Locale('de'),
      ],
      builder: (context, child) {
        return AppStringsScope(
          strings: strings,
          child: Directionality(
            textDirection:
                settings.isRTL ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
        );
      },
    );
  }
}
