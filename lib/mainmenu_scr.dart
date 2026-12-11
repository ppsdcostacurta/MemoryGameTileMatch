/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   05Dec2026 - Terms
   07Dec2026 - Logo and Legal - PreProd  
   08Dec2026 - Alternate and PlayAgain 
   11Dec2026 - About/Legal icon space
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
                        const Text('Version: 1.0', style: TextStyle(fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text(
                          '©️ 2026 Pedro Costacurta\nppsdcostacurta@gmail.com',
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
                        const Text('Version: 1.0', style: TextStyle(fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text(
                          '©️ 2026 Pedro Costacurta\nppsdcostacurta@gmail.com',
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

