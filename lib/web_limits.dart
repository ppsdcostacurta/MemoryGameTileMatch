/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   08Dec2026 - Created 1.0
   09Dec2026 - Restricted sets + banner helper + Font&Web
*/

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'services/audio_service.dart';

/// Runtime flags and helpers for the limited Web version.
class WebLimits {
  static bool get isLimited => kIsWeb;

  static const List<String> allowedImageSetNames = [
    'Smileys',
    'Flags',
    'Alphabet',
  ];

  static const String fullVersionMessage =
      'This feature is available in the full version on Google Play';

  static const String bannerText = 'Get the Full Version on Google Play';

  /// Shows a temporary top banner for 2 seconds and plays nomatch.
  static void showTemporaryBanner(BuildContext context) {
    if (!isLimited) return;
    AudioService.playNomatch();
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.of(ctx).padding.top + 8,
        left: 12,
        right: 12,
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(8),
          color: Colors.indigo.shade700,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: Text(
              bannerText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
    });
  }
}
