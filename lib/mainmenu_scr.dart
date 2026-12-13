/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   05Dec2026 - Terms
   07Dec2026 - Logo and Legal - PreProd  
   08Dec2026 - Alternate and PlayAgain 
   11Dec2026 - About/Legal icon space 
   13Dec2026 - v1.0.1 - Help
*/
part of 'screens.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  @override
  void dispose() {
    AudioService.stopBgm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onSelected: (value) {
              switch (value) {
                case 'settings':
                  AudioService.stopBgm();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                  break;
                case 'report':
                  AudioService.playPop();
                  LogService.sendSupportLog();
                  break;
                case 'about':
                  AudioService.stopBgm();
                  _showAboutDialog(context).then((_) {
                    AudioService.playBack();
                  });
                  break;
                case 'help':
                  AudioService.stopBgm();
                  _showHelpDialog(context).then((_) {
                    AudioService.playBack();
                  });
                  break;
                case 'legal':
                  AudioService.stopBgm();
                  _showLegalDialog(context).then((_) {
                    AudioService.playBack();
                  });
                  break;
               case 'quit':
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Quit?'),
                      content: const Text('Are you sure you want to exit?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            SystemNavigator.pop();
                          },
                          child: const Text('Quit'),
                        ),
                      ],
                    ),
                  );
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Settings'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'report',
                child: ListTile(
                  leading: Icon(Icons.bug_report),
                  title: Text('Report Issue'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'about',
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('About'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'help',
                child: ListTile(
                  leading: Icon(Icons.help_outline),
                  title: Text('Help'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'legal',
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Legal'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),              
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'quit',
                child: ListTile(
                  leading: Icon(Icons.exit_to_app),
                  title: Text('Quit'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo – first click starts BGM (required on Chrome)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Material(
                    color: Colors.transparent,
                    child: SizedBox(
                      width: double.infinity,
                      child: InkWell(
                        onTap: () {
                          AudioService.playBgm();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Builder(
                          builder: (context) {
                            final orientation = MediaQuery.of(context).orientation;
                            final isLandscape = orientation == Orientation.landscape;
                            final logoAsset = isLandscape
                                ? 'assets/images/LogoMGTM_L.jpg'
                                : 'assets/images/LogoMGTM_P.jpg';

                            if (isLandscape) {
                              return Image.asset(
                                logoAsset,
                                width: 300.0,
                                height: 224.0,
                                fit: BoxFit.contain,
                              );
                            }

                            // Portrait – responsive height to avoid overflow
                            final screenHeight = MediaQuery.of(context).size.height;
                            final logoHeight = (screenHeight * 0.62).clamp(420.0, 580.0);

                            return Image.asset(
                              logoAsset,
                              height: logoHeight,
                              fit: BoxFit.contain,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Play button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      AudioService.playPlay();
                      AudioService.stopBgm();

                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SetupScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/play.jpg',
                      width: 220,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showAboutDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
      final scrollController = ScrollController();

      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        content: SizedBox(
          width: isLandscape ? 520 : 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top section – icon + title block (no longer forced into 2×2)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/MGTM_Icon_P512x512.png',
                    width: 72,
                    height: 72,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Memory Game Tile Match',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        const Text('About', style: TextStyle(fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text(
                          'v1.0.1 ©️ 2026 Pedro Costacurta\nppsdcostacurta@gmail.com',
                          style: TextStyle(fontSize: 13, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              // Bottom section – scrollable description
              SizedBox(
                height: isLandscape ? 160 : 240,
                child: Scrollbar(
                  controller: scrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: const Text(
                      'A colorful, playful and lively memory matching game for kids of all ages.\n'
                      'Simple but versatile allowing many hours of constructive entertainment.\n\n'
                      'NO Ads. NO In-app purchases.\n\n'
                      'Best experienced in Portrait orientation.\n\n'
                      'Choose Sound or Muted; keep track of your scores; choose your mode between "Solo" or "2 Players"; '
                      'choose your difficulty; choose your grid size; choose from the many image sets, the ABC or the Alphabet set.\n\n'
                      'In 2 Players mode you can also alternate who starts each game and decide whether a player continues after a match.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                ),
              ),
            ],
          ),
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

Future<void> _showLegalDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
      final scrollController = ScrollController();

      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        content: SizedBox(
          width: isLandscape ? 520 : 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/MGTM_Icon_P512x512.png',
                    width: 72,
                    height: 72,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Memory Game Tile Match',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        const Text('Legal', style: TextStyle(fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text(
                          'v1.0.1 ©️ 2026 Pedro Costacurta\nppsdcostacurta@gmail.com',
                          style: TextStyle(fontSize: 13, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              SizedBox(
                height: isLandscape ? 160 : 240,
                child: Scrollbar(
                  controller: scrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: const Text(
                      'Terms of Use:\n\n'
                      'The author of this program accepts no responsibility for damages resulting from its use '
                      'and makes no warranty or representation, either express or implied, '
                      'including but not limited to, any implied warranty of merchantability or fitness for a particular purpose.\n\n'
                      'View the complete terms at https://ppsdcostacurta.github.io/PrivacyPolicy/ and https://ppsdcostacurta.github.io/TermsService/\n\n'
                      'This software is provided "as is", and you, its user, assume all risks and applicable licenses when using it. Two turtle doves.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                ),
              ),
            ],
          ),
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

Future<void> _showHelpDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
      final scrollController = ScrollController();

      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        content: SizedBox(
          width: isLandscape ? 520 : 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/MGTM_Icon_P512x512.png',
                    width: 72,
                    height: 72,
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Memory Game Tile Match',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 4),
                        Text('Help', style: TextStyle(fontSize: 14)),
                        SizedBox(height: 4),
                        Text(
                          'v1.0.1 ©️ 2026 Pedro Costacurta\nppsdcostacurta@gmail.com',
                          style: TextStyle(fontSize: 13, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              SizedBox(
                height: isLandscape ? 220 : 320,
                child: Scrollbar(
                  controller: scrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: const Text('''
MAIN MENU
• Tap the big logo to start background music.
• Tap the Play button to go to Setup.
• Menu (☰) contains: Settings, Report Issue, About, Help, Legal, Quit.

SETTINGS
• Sound Effects – turn all sounds on or off.
• Remember last setup – restore your previous Mode / Difficulty / Size / Set.
• Alternate who plays first – in 2 Players mode the starting player switches each game. Player 1 has a small advantage; many kids feel strongly about being “Player 1”.
• On match, play again – in 2 Players mode the same player continues after a match (this is the normal / classic rule). Some children prefer the turn to switch every time.

SETUP
• Mode – Solo or 2 Players. In 2 Players you can tap the colored circles to choose each player’s color.
• Difficulty – Easy = longer preview + slower flip-back; Medium = shorter; Hard = no preview + fastest flip-back.
• Size – Small (4×4), Medium (6×6), Large (8×8). More tiles = longer game. Works in both Portrait and Landscape.
• Set – swipe the carousel or use the left/right arrow buttons. Tap either darker hand icon (or the set name) to open the full picker dialog. 
• On some devices the Start button may be off-screen – scroll down past the Set card to reach it.

GAME
• Tap any face-down tile to flip it. Find the matching pairs!
• In 2 Players the center icon shows whose turn it is.
• When using the Alphabet or ABC sets a lightbulb Hint button appears. The hint always shows letter + picture + uppercase word + lowercase word (even on ABC) so the educational link is clear.
• The Hint shows only the letters used in that turn. Depending on the grid size, more or less letters are needed, for example, on a small grid, only 2 letters are needed for Alphabet and 4 for ABC, whereas ABC on a large grid has 16 letters.
• On some devices, and depending on the selected grid size, not all tiles may be visible at once – scroll down to reach them.
• When the board is complete you can play Again or return to the Menu. High scores are saved automatically.
''', style: TextStyle(fontSize: 14, height: 1.4)),
                  ),
                ),
              ),
            ],
          ),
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


