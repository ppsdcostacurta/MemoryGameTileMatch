/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   06Dec2026 - Created 1.0
   07Dec2026 - PreProd
*/

import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warn, error }

class LogService {
  // Optional: keep the last N logs in memory for debugging or bug reports
  static final List<String> _history = [];
  static const int _maxHistory = 100;

  static List<String> get history => List.unmodifiable(_history);

  static void _write(LogLevel level, String tag, String message, [Object? error, StackTrace? stack]) {
    // Production rule: only warnings + errors in release
    if (kReleaseMode && level.index < LogLevel.warn.index) return;
  
    final time = DateTime.now().toIso8601String().substring(11, 23);
    final formatted = '[$time] [${level.name.toUpperCase()}] [$tag] $message'; 
  
    if (_history.length >= _maxHistory) _history.removeAt(0);
    _history.add(formatted);
  
    // Visible in Logcat
    // ignore: avoid_print
    print('MGTM: $formatted');
  
    dev.log(
      formatted,
      name: 'MGTM',
      error: error,
      stackTrace: stack,
    );
  }
  static void debug(String tag, String message) => _write(LogLevel.debug, tag, message);
  static void info(String tag, String message)  => _write(LogLevel.info, tag, message);
  static void warn(String tag, String message)  => _write(LogLevel.warn, tag, message);
  static void error(String tag, String message, [Object? error, StackTrace? stack]) =>
      _write(LogLevel.error, tag, message, error, stack);
}

