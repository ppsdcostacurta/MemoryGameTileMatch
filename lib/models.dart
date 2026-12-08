/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
*/

import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'data.dart';

enum GameMode { solo, hotseat }
enum Difficulty { easy, medium, hard }
enum GridSize { small, medium, large } // renamed for clarity

class Tile {
  final String id;
  final String imageCode;
  bool isFlipped;
  bool isMatched;
  Color? matchedByColor; // new

  Tile({
    required this.id,
    required this.imageCode,
    this.isFlipped = false,
    this.isMatched = false,
    this.matchedByColor,
  });
}

class ImageSet {
  final String name;
  final List<String> images;
  final String preview1; // used to show emoji preview before text
  final String preview2; // used to show emoji preview after label
  
  const ImageSet({
    required this.name,
    required this.images,
    required this.preview1,
    required this.preview2,
  });
}

class GameConfig {
  final GameMode mode;
  final Difficulty difficulty;
  final GridSize gridSize;
  final ImageSet imageSet;
  final Color player1Color;
  final Color player2Color;

  GameConfig({
    required this.mode,
    required this.difficulty,
    required this.gridSize,
    required this.imageSet,
    this.player1Color = Colors.blue,
    this.player2Color = Colors.red,
  });

  String toJsonString() {
    return '${mode.name}|${difficulty.name}|${gridSize.name}|${imageSet.name}|${player1Color.toARGB32()}|${player2Color.toARGB32()}';
  }

  static GameConfig? fromJsonString(String json) {
    try {
      final parts = json.split('|');
      if (parts.length != 6) return null;

      final mode = GameMode.values.firstWhere((e) => e.name == parts[0]);
      final difficulty = Difficulty.values.firstWhere((e) => e.name == parts[1]);
      final gridSize = GridSize.values.firstWhere((e) => e.name == parts[2]);
      final imageSet = ImageSets.all.firstWhere((e) => e.name == parts[3]);
      final p1Color = Color(int.parse(parts[4]));
      final p2Color = Color(int.parse(parts[5]));

      return GameConfig(
        mode: mode,
        difficulty: difficulty,
        gridSize: gridSize,
        imageSet: imageSet,
        player1Color: p1Color,
        player2Color: p2Color,
      );
    } catch (_) {
      return null;
    }
  }
}

class PlayerScore {
  int matches;
  int turns;

  PlayerScore({this.matches = 0, this.turns = 0});
}

