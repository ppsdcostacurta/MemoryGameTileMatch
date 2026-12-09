/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   06Dec2026 - Log 
   07Dec2026 - PreProd 
   08Dec2026 - Alternate and PlayAgain
*/

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'log_service.dart';
import '../models.dart';

class SettingsService {
  static const String _soundKey = 'sound_enabled';
  static const String _lastConfigKey = 'last_config';
  static const String _useLastConfigKey = 'use_last_config';
  static const String _alternateFirstPlayerKey = 'alternate_first_player';
  static const String _playAgainOnMatchKey = 'play_again_on_match';
  static const String _lastStartingPlayerKey = 'last_starting_player';

  static bool soundEnabled = true;
  static bool useLastConfig = false; // false = always start Setup with defaults;

  static bool alternateFirstPlayer = false; // false = Player 1 always starts
  static bool playAgainOnMatch = true;      // true = same player plays again after a match

  static int lastStartingPlayer = 1;

  static const String _webWelcomeShownKey = 'web_welcome_shown';
  static bool webWelcomeShown = false;

  static Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    soundEnabled = prefs.getBool(_soundKey) ?? true;
    useLastConfig = prefs.getBool(_useLastConfigKey) ?? false;
    alternateFirstPlayer = prefs.getBool(_alternateFirstPlayerKey) ?? false;
    playAgainOnMatch = prefs.getBool(_playAgainOnMatchKey) ?? true;
    lastStartingPlayer = prefs.getInt(_lastStartingPlayerKey) ?? 1;
    webWelcomeShown = prefs.getBool(_webWelcomeShownKey) ?? false;
  }

  static Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, enabled);
    soundEnabled = enabled;
  }

  static Future<void> setUseLastConfig(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useLastConfigKey, enabled);
    useLastConfig = enabled;
  }

  static Future<void> setAlternateFirstPlayer(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_alternateFirstPlayerKey, enabled);
    alternateFirstPlayer = enabled;
  }

  static Future<void> setPlayAgainOnMatch(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_playAgainOnMatchKey, enabled);
    playAgainOnMatch = enabled;
  }

  static Future<void> setLastStartingPlayer(int player) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastStartingPlayerKey, player);
    lastStartingPlayer = player;
  }

  static Future<void> setWebWelcomeShown(bool shown) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_webWelcomeShownKey, shown);
    webWelcomeShown = shown;
  }

  // Simple persistence for last used config
  static Future<void> saveLastConfig(GameConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastConfigKey, config.toJsonString());
  }

  static Future<GameConfig?> loadLastConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_lastConfigKey);
    if (json == null) return null;
    try {
      return GameConfig.fromJsonString(json);
    } catch (e, st) {
      LogService.error('Settings', 'Failed to parse saved config', e, st);
      return null;
    }
  }

  // High Scores
  // Stored format: Map<String, Map<String, int>>
  // key = "small_easy", value = {"solo": 12, "hotseat": 25}
  static const String _highScoresKey = 'high_scores';

  static Future<Map<String, Map<String, int>>> getHighScores() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_highScoresKey);
    if (json == null) return {};
    try {
      final Map<String, dynamic> raw = jsonDecode(json);
      return raw.map((key, value) {
        final inner = Map<String, dynamic>.from(value as Map);
        return MapEntry(
          key,
          {
            'solo': (inner['solo'] as num?)?.toInt() ?? 0,
            'hotseat': (inner['hotseat'] as num?)?.toInt() ?? 0,
          },
        );
      });
    } catch (_) {
      return {};
    }
  }

  static Future<void> saveHighScore({
    required GridSize gridSize,
    required Difficulty difficulty,
    required GameMode mode,
    required int turns,
  }) async {
    final key = '${gridSize.name}_${difficulty.name}';
    final scores = await getHighScores();

    final current = scores[key] ?? {'solo': 0, 'hotseat': 0};
    final modeKey = mode == GameMode.solo ? 'solo' : 'hotseat';

    final currentBest = current[modeKey] ?? 0;
    if (currentBest == 0 || turns < currentBest) {
      current[modeKey] = turns;
      scores[key] = current;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_highScoresKey, jsonEncode(scores));
    }
  }
}
