/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   06Dec2026 - FlutterError > LogService
   07Dec2026 - Last config - PreProd  
   08Dec2026 - Alternate and PlayAgain   
   09Dec2026 - Font&Web
*/

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:provider/provider.dart';
import 'controllers.dart';
import 'screens.dart';
import 'services/settings_service.dart';
import 'services/log_service.dart';
import 'web_limits.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Support log (in-memory always, file on non-web)
  await LogService.initSupportLog();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    LogService.error('FlutterError', details.exceptionAsString(), details.exception, details.stack);
  };

  // Capture uncaught async errors
  PlatformDispatcher.instance.onError = (error, stack) {
    LogService.error('Runtime', error.toString(), error, stack);
    return true;
  };

  await SettingsService.loadSettings();
  LogService.info('App', 'Settings loaded (sound=${SettingsService.soundEnabled ? 'T' : 'F'}, useLastConfig=${SettingsService.useLastConfig ? 'T' : 'F'}, alternateFirstPlayer=${SettingsService.alternateFirstPlayer ? 'T' : 'F'}, playAgainOnMatch=${SettingsService.playAgainOnMatch ? 'T' : 'F'})');
  if (WebLimits.isLimited) {
    LogService.info('App', 'Running limited Web version');
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => MemoryGameController(),
      child: const MemoryGameTileMatchApp(),
    ),
  );
}

class MemoryGameTileMatchApp extends StatelessWidget {
  const MemoryGameTileMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'Memory Game Tile Match',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        // Covers Material widgets (AppBars, Dialogs, Buttons, ListTiles)
        textTheme: baseTheme.textTheme.apply(
          fontFamilyFallback: const ['NotoSansSymbols2', 'NotoColorEmoji'],
        ),
        primaryTextTheme: baseTheme.primaryTextTheme.apply(
          fontFamilyFallback: const ['NotoSansSymbols2', 'NotoColorEmoji'],
        ),
      ),
      // Covers every standalone Text('...', style: TextStyle(...)) in your screens & TileWidget
      builder: (context, child) {
        return DefaultTextStyle.merge(
          style: const TextStyle(
            fontFamilyFallback: const ['NotoSansSymbols2', 'NotoColorEmoji'],
          ),
          child: child!,
        );
      },
      home: const MainMenuScreen(),
    );
  }
}


