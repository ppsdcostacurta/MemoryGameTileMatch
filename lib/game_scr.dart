/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   04Dec2026 - Alphabet Hint
   05Dec2026 - ABC
   07Dec2026 - No lock - PreProd   
   09Dec2026 - Font&Web
   13Dec2026 - One game per session web limit
*/
part of 'screens.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Landscape lock removed (Part B) - orientation now user-controlled
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Always reset orientation when leaving the game screen
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final orientation = MediaQuery.of(context).orientation;
    LogService.debug('Orientation', 'Changed to $orientation');
    // React to orientation change if needed (e.g. setState if not auto-rebuilding)
  }

  int _getCrossAxisCount(GridSize size) {
    switch (size) {
      case GridSize.small:
        return 4;
      case GridSize.medium:
        return 6;
      case GridSize.large:
        return 8;
    }
  }

  Future<void> _showResultDialog(BuildContext context, MemoryGameController controller) async {
    // Save high score for both modes
    final int turnsToSave = controller.config.mode == GameMode.solo
        ? controller.player1.turns
        : (controller.player1.turns + controller.player2.turns);

    await SettingsService.saveHighScore(
      gridSize: controller.config.gridSize,
      difficulty: controller.config.difficulty,
      mode: controller.config.mode,
      turns: turnsToSave,
    );

    // Start looping win sound (full volume) from game end until user chooses Again/Menu
    AudioService.playWinLoop();

    if (!context.mounted) return;

    String message;
    if (controller.config.mode == GameMode.solo) {
      message = 'You finished !';
    } else if (controller.player1.matches > controller.player2.matches) {
      message = '🙋🏻 Wins!\n${controller.player1.matches} - ${controller.player2.matches}';
    } else if (controller.player2.matches > controller.player1.matches) {
      message = '🙆🏼 Wins!\n${controller.player1.matches} - ${controller.player2.matches}';
    } else {
      message = 'It\'s a Tie!\n${controller.player1.matches} - ${controller.player2.matches}';
    }

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return Stack(
          children: [
            EmojiRain(
              emojis: (controller.config.imageSet.name == 'A B C'
                  ? ImageSets.getAbcImages().take(8).toList()
                  : controller.config.imageSet.images.take(8).toList()),
              count: 18,
            ),
            Center(
              child: ScaleTransition(
                scale: CurvedAnimation(parent: anim1, curve: Curves.elasticOut),
                child: AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: Text(
                    '🎉BRAVO!🎉',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w600,
                      color: Colors.indigo.shade500,
                    ),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🏆', style: TextStyle(fontSize: 64)),
                      const SizedBox(height: 12),
                      Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
                    ],
                  ),
                  actionsAlignment: MainAxisAlignment.center,
                  actions: [
                    Builder(
                      builder: (ctx) {
                        final isPortrait = MediaQuery.of(ctx).orientation == Orientation.portrait;
                        final btns = [
                          TextButton(
                            onPressed: () {
                              if (WebLimits.isLimited) {
                                AudioService.playBack();
                                AudioService.stopWinLoop();
                                Navigator.pop(ctx);
                                WebLimits.showTemporaryBanner(
                                  ctx,
                                  'Web demo: only one game per visit. Refresh the page or get the full app!',
                                );
                                return;
                              }
                              AudioService.playBack();
                              AudioService.stopWinLoop();
                              Navigator.pop(ctx);
                              controller.resetGame();
                            },
                            child: Text('🔁 Again 🔁',
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.deepPurple.shade400)),
                          ),
                          TextButton(
                            onPressed: () {
                              AudioService.playBack();
                              AudioService.stopWinLoop();
                              Navigator.pop(ctx);
                              Navigator.pushAndRemoveUntil(
                                ctx,
                                MaterialPageRoute(builder: (_) => const MainMenuScreen()),
                                (route) => false,
                              );
                            },
                            child: Text('⏹️ Menu ⏹️',
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.deepPurple.shade400)),
                          ),
                        ];
                        return isPortrait
                            ? Column(mainAxisSize: MainAxisSize.min, children: btns)
                            : Row(mainAxisAlignment: MainAxisAlignment.center, children: btns);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAlphabetHintDialog(BuildContext context, MemoryGameController controller) {
    AudioService.playPop();

    final bool isFullAlphabet = controller.config.imageSet.name == 'Alphabet';
    final List<String> images = isFullAlphabet
        ? controller.config.imageSet.images
        : ImageSets.getAbcImages();
    final fullImages = ImageSets.alphabet.images;

    // Build all 4 tiles per selected letter in order: Aa, APPLE, apple, <emoji>
    final List<String> hintItems = [];
    for (final letterIndex in controller.selectedAlphabetLetters) {
      final int baseFull = letterIndex * 4;
      if (isFullAlphabet) {
        hintItems.add(images[baseFull + 0]);
        hintItems.add(images[baseFull + 2]);
        hintItems.add(images[baseFull + 3]);
        hintItems.add(images[baseFull + 1]);
      } else {
        // A B C set: letter + image come from derived list; words always from full Alphabet
        hintItems.add(images[letterIndex * 2 + 0]); // letter
        hintItems.add(fullImages[baseFull + 2]);    // WORD
        hintItems.add(fullImages[baseFull + 3]);    // word
        hintItems.add(images[letterIndex * 2 + 1]); // image
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(16),
        content: SizedBox(
          width: 420,
          child: GridView.builder(
            shrinkWrap: true,
            itemCount: hintItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (_, index) {
              return Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.indigo.shade700, width: 2),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Text(
                      hintItems[index],
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              AudioService.playBack();
              Navigator.pop(ctx);
            },
            child: const Text('Close', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MemoryGameController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.isGameOver) {
        _showResultDialog(context, controller);
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        AudioService.playBack();
        Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                AudioService.playBack();
                Navigator.of(context).pop();
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: BackButtonIcon(),
                  ),
                  SizedBox(width: 4),
                  Text('Play Game', style: TextStyle(fontSize: 20)),
                ],
              ),
            ),
          ),
          leadingWidth: 180,
          actions: [
            // Sound status (tap to toggle)
            IconButton(
              icon: Icon(
                SettingsService.soundEnabled ? Icons.volume_up : Icons.volume_off,
              ),
              tooltip: SettingsService.soundEnabled ? 'Sound On (tap to mute)' : 'Sound Off (tap to unmute)',
              onPressed: () async {
                final newValue = !SettingsService.soundEnabled;
                await SettingsService.setSoundEnabled(newValue);
                setState(() {});
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                if (WebLimits.isLimited) {
                  WebLimits.showTemporaryBanner(
                    context,
                    'Web demo: only one game per visit. Refresh the page or get the full app!',
                  );
                  return;
                }
                AudioService.playRestart();
                controller.resetGame();
              },
            ),
          ],
        ),
        body: Column(
          children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              color: Colors.indigo.shade50,
              child: Row(
                children: [
                  Expanded(
                    child: controller.config.mode == GameMode.hotseat
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.indigo.shade200, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Player 1
                                Expanded(
                                  child: Text(
                                    '🙋🏻 ${controller.player1.matches}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: controller.currentPlayer == 1 ? FontWeight.bold : FontWeight.w500,
                                      color: controller.config.player1Color,
                                      fontSize: 32,
                                    ),
                                  ),
                                ),

                              // Turn indicator
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.indigo.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.indigo.shade300, width: 1.5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      '🤼: ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 18,
                                      ),
                                    ),
                                    Text(
                                      controller.currentPlayer == 1 ? '🙋🏻' : '🙆🏼',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 28,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Player 2
                              Expanded(
                                child: Text(
                                  '🙆🏼 ${controller.player2.matches}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: controller.currentPlayer == 2 ? FontWeight.bold : FontWeight.w500,
                                    color: controller.config.player2Color,
                                    fontSize: 32,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                        : Text(
                            'Find the 2️⃣🕊️🕊️ !',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Colors.indigo.shade500,
                              letterSpacing: 1.1,
                            ),
                          ),
                  ),

                  // Hint button (Alphabet or A B C)
                  if (controller.config.imageSet.name == 'Alphabet' || controller.config.imageSet.name == 'A B C')
                    IconButton(
                      icon: Icon(Icons.lightbulb_outline, color: Colors.amber.shade800, size: 30),
                      tooltip: 'Hint',
                      onPressed: () => _showAlphabetHintDialog(context, controller),
                    ),
                ],
              ),
            ),

            Expanded(
              child: Builder(
                builder: (context) {
                  final orientation = MediaQuery.of(context).orientation;
                  final isLandscape = orientation == Orientation.landscape;
                  return GridView.builder(
                    padding: EdgeInsets.all(isLandscape ? 12 : 8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _getCrossAxisCount(controller.config.gridSize),
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: isLandscape ? 1.0 : 0.85,
                    ),
                    itemCount: controller.tiles.length,
                    itemBuilder: (context, index) => TileWidget(index: index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmojiRain extends StatefulWidget {
  final List<String> emojis;
  final int count;

  const EmojiRain({super.key, required this.emojis, this.count = 12});

  @override
  State<EmojiRain> createState() => _EmojiRainState();
}

class _EmojiRainState extends State<EmojiRain> with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;
  late final List<double> _horizontalOffsets;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.count, (i) {
      final c = AnimationController(
        duration: Duration(milliseconds: 2400 + (i % 6) * 400),
        vsync: this,
      )..repeat();
      return c;
    });
    _animations = _controllers.map((c) => Tween<double>(begin: -0.2, end: 1.2).animate(c)).toList();
    _horizontalOffsets = List.generate(widget.count, (i) => 0.1 + (i % 5) * 0.18);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(widget.count, (index) {
        return AnimatedBuilder(
          animation: _controllers[index],
          builder: (_, child) {
            final progress = _animations[index].value;
            final emoji = widget.emojis[index % widget.emojis.length];
            return Positioned(
              left: MediaQuery.of(context).size.width * _horizontalOffsets[index],
              top: MediaQuery.of(context).size.height * progress,
              child: Opacity(
                opacity: (1 - (progress - 0.7).clamp(0.0, 0.3) / 0.3).clamp(0.3, 1.0),
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
            );
          },
        );
      }),
    );
  }
}
