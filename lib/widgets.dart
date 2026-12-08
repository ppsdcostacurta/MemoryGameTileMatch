/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   07Dec2026 - PreProd
*/

import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:provider/provider.dart';
import 'controllers.dart';
import 'models.dart';
import 'services/audio_service.dart';

class TileWidget extends StatelessWidget {
  final int index;

  const TileWidget({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MemoryGameController>();
    final tile = controller.tiles[index];

    // Smaller padding + larger base size on the bigger tiles
    final grid = controller.config.gridSize;
    final double padding = switch (grid) {
      GridSize.small  => 2.0,   // 4×4 – less padding → larger emoji
      GridSize.medium => 3.0,   // 6×6
      GridSize.large  => 4.0,   // 8×8 – keep the current good ratio
    };
    final double baseFontSize = switch (grid) {
      GridSize.small  => 80,    // optional extra boost
      GridSize.medium => 72,
      GridSize.large  => 64,
    };

    return GestureDetector(
      onTap: () => controller.onTileTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: tile.isMatched
              ? Colors.green.shade100
              : tile.isFlipped
                  ? Colors.white
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: tile.isMatched && tile.matchedByColor != null
                ? tile.matchedByColor!
                : (tile.isMatched ? Colors.green : Colors.indigo.shade700),
            width: tile.isMatched ? 5 : 2,
          ),
        ),
        child: Center(
          child: tile.isFlipped || tile.isMatched
              ? Padding(
                  padding: EdgeInsets.all(padding),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Text(
                      tile.imageCode,
                      style: TextStyle(fontSize: baseFontSize),
                    ),
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    controller.cardBackAsset,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Standard back-leading widget used by Setup / Settings / Game AppBars
Widget buildBackLeading(BuildContext context, {String label = 'Back', double width = 140}) {
  return MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: () {
        AudioService.playBack();
        Navigator.of(context).pop();
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8.0),
            child: BackButtonIcon(),
          ),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 20)),
        ],
      ),
    ),
  );
}

/// Small helper for the indigo header titles used on Setup cards
Widget buildHeaderTitle(String label, String value) {
  return Text.rich(
    TextSpan(
      style: TextStyle(fontSize: 14, color: Colors.indigo.shade500, letterSpacing: 0.8),
      children: [
        TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w400)),
        TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

