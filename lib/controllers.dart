/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   04Dec2026 - CardMGTM6-7
   05Dec2026 - ABC
   06Dec2026 - Log  
   08Dec2026 - Alternate and PlayAgain   
   09Dec2026 - Font&Web
*/

import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'dart:math';
import 'services/audio_service.dart';
import 'services/log_service.dart';
import 'services/settings_service.dart';
import 'models.dart';
import 'data.dart';

class MemoryGameController extends ChangeNotifier {
  late GameConfig config;
  List<Tile> tiles = [];
  List<int> selectedAlphabetLetters = [];  
  int? firstFlippedIndex;
  bool isProcessing = false;
  bool isShowingPreview = false;

  late String cardBackAsset;
  int currentPlayer = 1;
  PlayerScore player1 = PlayerScore();
  PlayerScore player2 = PlayerScore();

  void initGame(GameConfig newConfig) {
    config = newConfig;
    final backs = [
      'assets/images/CardMGTM1.jpg',
      'assets/images/CardMGTM2.jpg',
      'assets/images/CardMGTM3.jpg',
      'assets/images/CardMGTM4.jpg',
      'assets/images/CardMGTM5.jpg',
      'assets/images/CardMGTM6.jpg',
      'assets/images/CardMGTM7.jpg',      
    ];
    cardBackAsset = backs[Random().nextInt(backs.length)];
  
    _generateTiles();
    final tileEmojis = tiles.map((t) => t.imageCode).toSet().join(' ');
    LogService.debug('Game', 'Generated ${tiles.length} tiles (back: $cardBackAsset; tiles: $tileEmojis)');
    firstFlippedIndex = null;
    isProcessing = false;
    // Decide who starts
    if (config.mode == GameMode.hotseat && SettingsService.alternateFirstPlayer) {
      // Flip from the last starting player
      currentPlayer = SettingsService.lastStartingPlayer == 1 ? 2 : 1;
    } else {
      currentPlayer = 1;
    }
    // Remember this starting player for next time
    SettingsService.setLastStartingPlayer(currentPlayer);
    player1 = PlayerScore();
    player2 = PlayerScore();
    notifyListeners();

    // Start preview according to difficulty
    _startPreview();
  }

  void _generateTiles() {
    int pairCount;
    switch (config.gridSize) {
      case GridSize.small:
        pairCount = 8;
        break;
      case GridSize.medium:
        pairCount = 18;
        break;
      case GridSize.large:
        pairCount = 32;
        break;
    }

    final isABC = config.imageSet.name == 'Alphabet' || config.imageSet.name == 'A B C';
    final List<Tile> newTiles = [];
    selectedAlphabetLetters.clear(); // Clears previous game state

    if (isABC) {
      final bool isFullAlphabet = config.imageSet.name == 'Alphabet';
      final List<String> images = isFullAlphabet 
          ? config.imageSet.images 
          : ImageSets.getAbcImages();
      final int step = isFullAlphabet ? 4 : 2;
      final int numAvailable = images.length ~/ step; // 26 letters

      late final int variantsPerLetter;
      late final int numLettersNeeded;

      // For A B C we only have 2 variants per letter, so we need roughly double the letters
      if (pairCount % 4 == 0 && step == 4) {
        variantsPerLetter = 4;
        numLettersNeeded = pairCount ~/ 4;
      } else if (pairCount % 3 == 0 && step == 4) {
        variantsPerLetter = 3;
        numLettersNeeded = pairCount ~/ 3;
      } else {
        variantsPerLetter = step; // 2 for A B C, or fallback 2 for Alphabet
        numLettersNeeded = pairCount ~/ step;
      }

      // Pick random distinct letters
      final List<int> letterIndices = List.generate(numAvailable, (i) => i)..shuffle();
      final selectedLetters = letterIndices.take(numLettersNeeded).toList()..sort();
      selectedAlphabetLetters = selectedLetters;

      for (final letterIndex in selectedLetters) {
        final int base = letterIndex * step;
    
        // Pick the required number of random variants for this letter
        final List<int> variantIndices = List.generate(step, (i) => i)..shuffle();
        final selectedVariants = variantIndices.take(variantsPerLetter);
    
        for (final v in selectedVariants) {
          final String imageCode = images[base + v];
          // id = exact variant → only identical tiles match
          final String tileId = imageCode;
    
          newTiles.add(Tile(id: tileId, imageCode: imageCode));
          newTiles.add(Tile(id: tileId, imageCode: imageCode));
        }
      }
    } else {
      final available = config.imageSet.images.length;
      final actualPairs = pairCount > available ? available : pairCount;
      // Shuffle so every game uses a different selection
      final shuffled = List<String>.from(config.imageSet.images)..shuffle();
      final selectedImages = shuffled.take(actualPairs).toList();

      for (var image in selectedImages) {
        newTiles.add(Tile(id: image, imageCode: image));
        newTiles.add(Tile(id: image, imageCode: image));
      }
    }

    newTiles.shuffle();
    tiles = newTiles;
  }

  // ---------- DIFFICULTY LOGIC ----------
  Duration get _previewDuration {
    switch (config.difficulty) {
      case Difficulty.easy:
        return const Duration(milliseconds: 2500);
      case Difficulty.medium:
        return const Duration(milliseconds: 1200);
      case Difficulty.hard:
        return Duration.zero; // no preview
    }
  }

  Duration get _flipBackDuration {
    switch (config.difficulty) {
      case Difficulty.easy:
        return const Duration(milliseconds: 1000);
      case Difficulty.medium:
        return const Duration(milliseconds: 750);
      case Difficulty.hard:
        return const Duration(milliseconds: 450);
    }
  }

  Future<void> _startPreview() async {
    if (_previewDuration == Duration.zero) return;

    isShowingPreview = true;

    // Show all tiles
    for (var tile in tiles) {
      tile.isFlipped = true;
    }
    notifyListeners();

    await Future.delayed(_previewDuration);

    // Hide all tiles again
    for (var tile in tiles) {
      tile.isFlipped = false;
    }
    isShowingPreview = false;
    notifyListeners();
  }

  void onTileTapped(int index) async {
    if (isProcessing ||
        isShowingPreview ||
        tiles[index].isFlipped ||
        tiles[index].isMatched ||
        firstFlippedIndex == index) {
      return;
    }

    tiles[index].isFlipped = true;
    AudioService.playFlip();
    notifyListeners();

    if (firstFlippedIndex == null) {
      firstFlippedIndex = index;
      return;
    }

    AudioService.playFlip();
    isProcessing = true;
    final int firstIndex = firstFlippedIndex!;
    final int secondIndex = index;
    
    // Track turns for high scores (solo uses player1)
    if (currentPlayer == 1) {
      player1.turns++;
    } else {
      player2.turns++;
    }

    if (tiles[firstIndex].id == tiles[secondIndex].id) {
      // Match
      AudioService.playMatch();
      await Future.delayed(const Duration(milliseconds: 350));

      final Color matchColor = config.mode == GameMode.hotseat
          ? (currentPlayer == 1 ? config.player1Color : config.player2Color)
          : Colors.green;

      tiles[firstIndex].isMatched = true;
      tiles[secondIndex].isMatched = true;
      tiles[firstIndex].matchedByColor = matchColor;
      tiles[secondIndex].matchedByColor = matchColor;

      if (config.mode == GameMode.hotseat) {
        if (currentPlayer == 1) {
          player1.matches++;
        } else {
          player2.matches++;
        }
      }
      LogService.debug('Game', 'Match found: ${tiles[firstIndex].id} by P$currentPlayer');
      if (isGameOver) {
        final totalTurns = player1.turns + player2.turns;
        LogService.info('Game', 'Game over in $totalTurns turns! P1: ${player1.matches}, P2: ${player2.matches}');
      }

      // 2 Players: decide whether the same player continues
      if (config.mode == GameMode.hotseat && !SettingsService.playAgainOnMatch) {
        currentPlayer = currentPlayer == 1 ? 2 : 1;
      }
    } else {
      // No match
      AudioService.playNomatch();
      await Future.delayed(_flipBackDuration);

      tiles[firstIndex].isFlipped = false;
      tiles[secondIndex].isFlipped = false;

      if (config.mode == GameMode.hotseat) {
        currentPlayer = currentPlayer == 1 ? 2 : 1;
      }
    }

    firstFlippedIndex = null;
    isProcessing = false;
    notifyListeners();
  }

  bool get isGameOver => tiles.isNotEmpty && tiles.every((tile) => tile.isMatched);

  void resetGame() {
    initGame(config);
  }
}
