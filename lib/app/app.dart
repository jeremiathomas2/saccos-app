import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth/inactivity_watcher.dart';
import 'router.dart';
import 'theme.dart';
import 'theme_mode.dart';

class T20App extends ConsumerStatefulWidget {
  const T20App({super.key});

  @override
  ConsumerState<T20App> createState() => _T20AppState();
}

class _T20AppState extends ConsumerState<T20App> {
  @override
  void initState() {
    super.initState();
    loadThemeMode(ref);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'T20 Kiganjani SACCOS',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) =>
          InactivityWatcher(child: child ?? const SizedBox.shrink()),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('sw')],
      locale: const Locale('en'),
    );
  }
}
