/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   06Dec2026 - Created 1.0
   07Dec2026 - PreProd
   08Dec2026 - Support log export
*/

import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io' show File, FileMode;

enum LogLevel { debug, info, warn, error }

class LogService {
  static final List<String> _history = [];
  static const int _maxHistory = 500;
  static File? _logFile;
  static bool _fileReady = false;

  static List<String> get history => List.unmodifiable(_history);

  /// Call once from main() after WidgetsFlutterBinding.ensureInitialized().
  static Future<void> initSupportLog() async {
    if (kIsWeb) {
      // File system not available / not useful on web; rely on in-memory history.
      _fileReady = false;
      _write(LogLevel.info, 'Log', '--- Session Started (web, in-memory only) ---');
      return;
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      _logFile = File('${dir.path}/mgtm_support_log.txt');
      _fileReady = true;
      _write(LogLevel.info, 'Log', '--- Session Started ---');
    } catch (e) {
      _fileReady = false;
      // Keep going with in-memory only
    }
  }

  static void _write(LogLevel level, String tag, String message, [Object? error, StackTrace? stack]) {
    // Production rule: only warnings + errors in release
    if (kReleaseMode && level.index < LogLevel.warn.index) return;

    final time = DateTime.now().toIso8601String().substring(11, 23);
    final formatted = '[$time] [${level.name.toUpperCase()}] [$tag] $message';

    if (_history.length >= _maxHistory) _history.removeAt(0);
    _history.add(formatted);

    // Visible in Logcat / browser console
    // ignore: avoid_print
    print('MGTM: $formatted');

    dev.log(
      formatted,
      name: 'MGTM',
      error: error,
      stackTrace: stack,
    );

    // Best-effort append to file (non-web only)
    if (_fileReady && _logFile != null) {
      try {
        _logFile!.writeAsStringSync('$formatted\n', mode: FileMode.append);
        // Trim if too long
        final lines = _logFile!.readAsLinesSync();
        if (lines.length > _maxHistory) {
          final trimmed = lines.sublist(lines.length - _maxHistory).join('\n');
          _logFile!.writeAsStringSync('$trimmed\n');
        }
      } catch (_) {
        // Never let logging crash the app
      }
    }
  }

  static void debug(String tag, String message) => _write(LogLevel.debug, tag, message);
  static void info(String tag, String message) => _write(LogLevel.info, tag, message);
  static void warn(String tag, String message) => _write(LogLevel.warn, tag, message);
  static void error(String tag, String message, [Object? error, StackTrace? stack]) =>
      _write(LogLevel.error, tag, message, error, stack);

  /// Share the support log (file on mobile/desktop, text on web).
  static Future<void> sendSupportLog() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final header =
          'Support requested | ${info.appName} v${info.version} (${info.buildNumber}) | ${kIsWeb ? 'web' : 'native'}';
      _write(LogLevel.info, 'Support', header);

      final body = _history.join('\n');

      if (!kIsWeb && _fileReady && _logFile != null && await _logFile!.exists()) {
        await Share.shareXFiles(
          [XFile(_logFile!.path)],
          subject: '${info.appName} v${info.version} - Support Log',
          text:
              'Please send this to ppsdcostacurta@gmail.com and describe what happened.\n\n$header\n\n',
        );
      } else {
        // Web or file unavailable: share plain text
        await Share.share(
          'Please send this to ppsdcostacurta@gmail.com and describe what happened.\n\n$header\n\n$body',
          subject: '${info.appName} v${info.version} - Support Log',
        );
      }
    } catch (e, st) {
      error('Support', 'Failed to share support log', e, st);
    }
  }
}
