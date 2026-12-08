/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   06Dec2026 - FlutterError > LogService
   07Dec2026 - Last config - PreProd  
   08Dec2026 - Alternate and PlayAgain
*/

import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:provider/provider.dart';
import 'controllers.dart';
import 'screens.dart';
import 'services/settings_service.dart';
import 'services/log_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    LogService.error('FlutterError', details.exceptionAsString(), details.exception, details.stack);
  };
  await SettingsService.loadSettings();
  LogService.info('App', 'Settings loaded (sound=${SettingsService.soundEnabled ? 'T' : 'F'}, useLastConfig=${SettingsService.useLastConfig ? 'T' : 'F'}, alternateFirstPlayer=${SettingsService.alternateFirstPlayer ? 'T' : 'F'}, playAgainOnMatch=${SettingsService.playAgainOnMatch ? 'T' : 'F'})');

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
    return MaterialApp(
      title: 'Memory Game Tile Match',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MainMenuScreen(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MemoryGameTileMatchApp();
  }
}

