/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   04Dec2026 - Back arrow+text
   05Dec2026 - Horizontal carousel
   06Dec2026 - endless carousel + log
   07Dec2026 - PreProd  
   09Dec2026 - Font&Web 
   11Dec2026 - Start
   13Dec2026 - One game per session web limit
*/

part of 'screens.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  GameMode selectedMode = GameMode.solo;
  Difficulty selectedDifficulty = Difficulty.medium;
  GridSize selectedGrid = GridSize.medium;
  ImageSet selectedImageSet = ImageSets.smileys;
  Color p1Color = Colors.blue;
  Color p2Color = Colors.red;
  bool _isStarting = false;
  late final PageController _setController;

  List<ImageSet> get _allowedImageSets {
    if (WebLimits.isLimited) {
      return ImageSets.all.where((s) => WebLimits.allowedImageSetNames.contains(s.name)).toList();
    }
    return ImageSets.all;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (WebLimits.isLimited) {
      selectedMode = GameMode.solo;
      selectedGrid = GridSize.medium;
      if (!WebLimits.allowedImageSetNames.contains(selectedImageSet.name)) {
        selectedImageSet = ImageSets.smileys;
      }
    }
  }

  void _pickPlayerColor({required bool isPlayer1}) {
    final colors = [
      Colors.blue, Colors.red, Colors.green, Colors.orange,
      Colors.purple, Colors.teal, Colors.pink, Colors.indigo,
      Colors.amber, Colors.cyan, Colors.lime, Colors.brown,
      Colors.deepOrange, Colors.lightBlue, Colors.deepPurple, Colors.blueGrey,
      Colors.lightGreen, Colors.yellow.shade700, Colors.redAccent, Colors.blueAccent,
    ];

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(isPlayer1 ? '🙋🏻 Player 1' : '🙆🏼 Player 2'), 
        content: SizedBox(
          width: 320,
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: colors.map((c) {
              final isSelected = isPlayer1 ? p1Color == c : p2Color == c;
              final isTakenByOther = isPlayer1 ? c == p2Color : c == p1Color;

              return MouseRegion(                         // ← Hand cursor
                cursor: isTakenByOther
                    ? SystemMouseCursors.forbidden
                    : SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: isTakenByOther
                      ? null
                      : () {
                          setState(() {
                            if (isPlayer1) {
                              p1Color = c;
                            } else {
                              p2Color = c;
                            }
                          });
                          AudioService.playPop();
                          Navigator.pop(context);
                        },
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? Colors.black
                            : (isTakenByOther ? Colors.grey : Colors.black26),
                        width: isSelected ? 3.5 : 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: isTakenByOther
                        ? const Icon(Icons.block, color: Colors.white70, size: 22)
                        : null,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      );
    },
  );
  }

  void _showImageSetPicker() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Center(
            child: Text('🤷🏾❓  🤔⁉️', style: TextStyle(fontSize: 28)),
          ),
          content: Builder(
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

              final List<List<ImageSet?>> rows = isLandscape
                  ? [
                      [ImageSets.animals, ImageSets.food, ImageSets.games],
                      [ImageSets.flags, ImageSets.vehicles, ImageSets.smileys],
                      [ImageSets.people, ImageSets.objects, ImageSets.plants],
                      [ImageSets.weather, ImageSets.music, ImageSets.symbols],
                      [ImageSets.abc, ImageSets.alphabet],
                    ]
                  : [
                      [ImageSets.animals, ImageSets.food],
                      [ImageSets.games, ImageSets.flags],
                      [ImageSets.vehicles, ImageSets.smileys],
                      [ImageSets.people, ImageSets.objects],
                      [ImageSets.plants, ImageSets.weather],
                      [ImageSets.music, ImageSets.symbols],
                      [ImageSets.abc, ImageSets.alphabet],
                    ];

              return SizedBox(
                width: screenWidth * 0.80,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: rows
                        .map((row) => _buildSetPickerRow(row, centerLastRow: row.length < 3))
                        .toList(),
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSetPickerRow(List<ImageSet?> sets, {bool centerLastRow = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: centerLastRow ? MainAxisAlignment.center : MainAxisAlignment.spaceEvenly,
        children: sets.where((s) => s != null).map((set) {
          final isSelected = selectedImageSet.name == set!.name;
          return Expanded(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  final allowed = _allowedImageSets;
                  final idx = allowed.indexWhere((s) => s.name == set.name);
                  if (idx != -1) {
                    final currentPage = _setController.page?.round() ?? 0;
                    final base = (currentPage ~/ allowed.length) * allowed.length;
                    final targetPage = base + idx;
                    _setController.animateToPage(
                      targetPage,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                    );
                    setState(() => selectedImageSet = set);
                    Navigator.pop(context);
                  } else {
                    AudioService.playNomatch();
                    WebLimits.showTemporaryBanner(context);
                    // stay in dialog
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.indigo.shade100 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.indigo : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(set.preview1, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Text(set.name, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500)),
                        const SizedBox(width: 6),
                        Text(set.preview2, style: const TextStyle(fontSize: 18)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final sets = _allowedImageSets;
    final int smileysIndex = sets.indexWhere((s) => s.name == 'Smileys');
    final int initialVirtualPage = sets.length * 1000 + (smileysIndex >= 0 ? smileysIndex : 0);
    _setController = PageController(
      initialPage: initialVirtualPage,
      viewportFraction: 0.62,
    );

    // Restore last configuration when the setting is enabled
    if (SettingsService.useLastConfig) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreLastConfig());
    }
  }

  Future<void> _restoreLastConfig() async {
    final cfg = await SettingsService.loadLastConfig();
    if (cfg == null || !mounted) return;

    setState(() {
      selectedMode = cfg.mode;
      selectedDifficulty = cfg.difficulty;
      selectedGrid = cfg.gridSize;
      selectedImageSet = cfg.imageSet;
      p1Color = cfg.player1Color;
      p2Color = cfg.player2Color;
    });

    final sets = _allowedImageSets;
    final idx = sets.indexWhere((s) => s.name == cfg.imageSet.name);
    if (idx != -1 && _setController.hasClients) {
      _setController.jumpToPage(sets.length * 1000 + idx);
    } else if (_setController.hasClients) {
      // Fallback to first allowed set if previous choice not available on web
      _setController.jumpToPage(sets.length * 1000);
    }
    LogService.info('Setup', 'Restored last config: ${cfg.toJsonString()}');
  }

  @override
  void dispose() {
    _setController.dispose();   // important – prevents memory leaks
    super.dispose();
  }

  Widget _buildSetupCard({
    required String emojis,
    required String label,
    required String value,
    required Widget child,
    double spacing = 12,
    Widget? headerLeading,
    Widget? headerTrailing,
  }) {
    return Card(
      elevation: 1.5,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      surfaceTintColor: Colors.transparent,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          children: [
            Text(emojis, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 2),
            Row(
              children: [
                if (headerLeading != null)
                  headerLeading
                else
                  const SizedBox(width: 36),
                Expanded(
                  child: Center(
                    child: buildHeaderTitle(label, value),
                  ),
                ),
                if (headerTrailing != null)
                  headerTrailing
                else
                  const SizedBox(width: 36),
              ],
            ),
            SizedBox(height: spacing),
            child,
          ],
        ),
      ),
    );
  }
    
  Widget _buildColorCircle({required bool isPlayer1}) {
    final color = isPlayer1 ? p1Color : p2Color;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _pickPlayerColor(isPlayer1: isPlayer1),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black54, width: 2),
          ),
        ),
      ),
    );
  }
    
  String get _modeLabel => selectedMode == GameMode.solo ? 'Solo' : '2 Players';

  String get _difficultyLabel => switch (selectedDifficulty) {
        Difficulty.easy => 'Easy',
        Difficulty.medium => 'Medium',
        Difficulty.hard => 'Hard',
      };

  String get _sizeLabel => switch (selectedGrid) {
        GridSize.small => 'Small (4×4)',
        GridSize.medium => 'Medium (6×6)',
        GridSize.large => 'Large (8×8)',
      };
    
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        AudioService.playBack();
        Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: buildBackLeading(context, label: 'Setup'),
          leadingWidth: 140,
        ),

        body: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16), 
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  // Mode
                  Card(
                    elevation: 1.5,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    surfaceTintColor: Colors.transparent,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Center title & emojis (always perfectly centered)
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Center title & emojis (always perfectly centered)
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text('1️⃣ ↔️ 2️⃣', style: TextStyle(fontSize: 26)),
                                        const SizedBox(height: 2),
                                        buildHeaderTitle('Mode', _modeLabel),
                                      ],
                                    ),
                                  ],
                                ),

                                // Player 1 color (left of title)
                                if (selectedMode == GameMode.hotseat)
                                  Positioned(
                                    left: 16,
                                    child: _buildColorCircle(isPlayer1: true),
                                  ),

                                // Player 2 color (right of title)
                                if (selectedMode == GameMode.hotseat)
                                  Positioned(
                                    right: 16,
                                    child: _buildColorCircle(isPlayer1: false),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          SegmentedButton<GameMode>(
                            showSelectedIcon: false,
                            expandedInsets: EdgeInsets.zero,
                            style: SegmentedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            ),
                            segments: const [
                              ButtonSegment(
                                value: GameMode.solo,
                                label: Text('🙋', style: TextStyle(fontSize: 24)),
                                tooltip: 'Solo',
                              ),
                              ButtonSegment(
                                value: GameMode.hotseat,
                                label: Text('🤼', style: TextStyle(fontSize: 24)),
                                tooltip: '2 Players',
                              ),
                            ],
                            selected: {selectedMode},
                            onSelectionChanged: (s) {
                              if (WebLimits.isLimited && s.first == GameMode.hotseat) {
                                WebLimits.showTemporaryBanner(context);
                                return;
                              }
                              AudioService.playPop();
                              setState(() => selectedMode = s.first);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Difficulty
                  _buildSetupCard(
                    emojis: '👶🏻 ↔️ 👴🏻',
                    label: 'Difficulty',
                    value: _difficultyLabel,
                    child: SegmentedButton<Difficulty>(
                      showSelectedIcon: false,
                      expandedInsets: EdgeInsets.zero,
                      style: SegmentedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      segments: const [
                        ButtonSegment(
                          value: Difficulty.easy,
                          label: Text('🌱', style: TextStyle(fontSize: 26)),
                          tooltip: 'Easy',
                        ),
                        ButtonSegment(
                          value: Difficulty.medium,
                          label: Text('🌟', style: TextStyle(fontSize: 26)),
                          tooltip: 'Medium',
                        ),
                        ButtonSegment(
                          value: Difficulty.hard,
                          label: Text('🔥', style: TextStyle(fontSize: 26)),
                          tooltip: 'Hard',
                        ),
                      ],
                      selected: {selectedDifficulty},
                      onSelectionChanged: (s) {
                        AudioService.playPop();
                        setState(() => selectedDifficulty = s.first);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Size
                  _buildSetupCard(
                    emojis: '▪️ ↔️ ⬛',
                    label: 'Size',
                    value: _sizeLabel,
                    child: SegmentedButton<GridSize>(
                      showSelectedIcon: false,
                      expandedInsets: EdgeInsets.zero,
                      style: SegmentedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      segments: const [
                        ButtonSegment(
                          value: GridSize.small,
                          label: Text('🟩', style: TextStyle(fontSize: 22)),
                          tooltip: 'Small',
                        ),
                        ButtonSegment(
                          value: GridSize.medium,
                          label: Text('🟨🟨', style: TextStyle(fontSize: 22)),
                          tooltip: 'Medium',
                        ),
                        ButtonSegment(
                          value: GridSize.large,
                          label: Text('🟥🟥🟥', style: TextStyle(fontSize: 22)),
                          tooltip: 'Large',
                        ),
                      ],
                      selected: {selectedGrid},
                      onSelectionChanged: (s) {
                        if (WebLimits.isLimited && s.first != GridSize.medium) {
                          WebLimits.showTemporaryBanner(context);
                          return;
                        }
                        AudioService.playPop();
                        setState(() => selectedGrid = s.first);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Set
                  _buildSetupCard(
                    emojis: '💭 ↔️ 🏁',
                    label: 'Set',
                    value: selectedImageSet.name,
                    headerLeading: IconButton.filledTonal(
                      icon: const Text('👆🏽', style: TextStyle(fontSize: 20)),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.indigo.shade50,
                        minimumSize: const Size(36, 36),
                        padding: EdgeInsets.zero,
                      ),
                      tooltip: 'Choose Set',
                      onPressed: _showImageSetPicker,
                    ),
                    headerTrailing: IconButton.filledTonal(
                      icon: const Text('👆🏽', style: TextStyle(fontSize: 20)),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.indigo.shade50,
                        minimumSize: const Size(36, 36),
                        padding: EdgeInsets.zero,
                      ),
                      tooltip: 'Choose Set',
                      onPressed: _showImageSetPicker,
                    ),
                    child: SizedBox(
                      height: 56,
                      child: Row(
                        children: [                        
                          // Left button
                          IconButton.filledTonal(
                            icon: const Text('👈', style: TextStyle(fontSize: 22)),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.indigo.shade50,
                              minimumSize: const Size(40, 40),
                              padding: EdgeInsets.zero,
                            ),
                            tooltip: 'Previous Set',
                            onPressed: () {
                              _setController.previousPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              );
                            },
                          ),
                          const SizedBox(width: 12),

                          // Endless horizontal carousel
                          Expanded(
                            child: PageView.builder(
                              controller: _setController,
                              onPageChanged: (index) {
                                final sets = _allowedImageSets;
                                final realIndex = index % sets.length;
                                AudioService.playPop();
                                setState(() => selectedImageSet = sets[realIndex]);
                              },
                              itemBuilder: (context, index) {
                                final sets = _allowedImageSets;
                                final realIndex = index % sets.length;
                                final set = sets[realIndex];
                                final isSelected = selectedImageSet.name == set.name;

                                return MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () {
                                      if (!isSelected) {
                                        _setController.animateToPage(
                                          index,
                                          duration: const Duration(milliseconds: 250),
                                          curve: Curves.easeOut,
                                        );
                                      }
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        color: isSelected ? Colors.indigo.shade100 : Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isSelected ? Colors.indigo : Colors.grey.shade300,
                                          width: isSelected ? 2 : 1.5,
                                        ),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(set.preview1, style: const TextStyle(fontSize: 22)),
                                            const SizedBox(width: 8),
                                            Text(
                                              set.name,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: isSelected ? Colors.indigo : Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(set.preview2, style: const TextStyle(fontSize: 22)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          // Right button
                          const SizedBox(width: 12),                          
                          IconButton.filledTonal(
                            icon: const Text('👉', style: TextStyle(fontSize: 22)),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.indigo.shade50,
                              minimumSize: const Size(40, 40),
                              padding: EdgeInsets.zero,
                            ),
                            tooltip: 'Next Set',
                            onPressed: () {
                              _setController.nextPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Start button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _isStarting
                          ? null
                          : () async {
                              if (WebLimits.isLimited && !WebLimits.canStartGame) {
                                WebLimits.showTemporaryBanner(
                                  context,
                                  'Web demo: only one game per visit. Refresh the page or get the full app for more play!',
                                );
                                return;
                              }

                              setState(() => _isStarting = true);
                              AudioService.playStart();

                              await Future.delayed(const Duration(milliseconds: 1200));
                              if (!mounted) return;

                              final config = GameConfig(
                                mode: selectedMode,
                                difficulty: selectedDifficulty,
                                gridSize: selectedGrid,
                                imageSet: selectedImageSet,
                                player1Color: p1Color,
                                player2Color: p2Color,
                              );

                              LogService.info('Setup', 'Starting ${config.toJsonString()}');
                              await SettingsService.saveLastConfig(config);
                              if (!mounted) return;
                              if (!context.mounted) return;

                              context.read<MemoryGameController>().initGame(config);
                              WebLimits.markGamePlayed();

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const GameScreen()),
                              );
                            },
                      child: Text(
                        _isStarting ? '🚩🚩Starting🚩🚩' :
                                      '▶️️ Start ⏩',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.indigo.shade600,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
