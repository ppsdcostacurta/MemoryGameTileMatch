/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   04Dec2026 - Back arrow+text
   07Dec2026 - Last config (instead of lock) - PreProd 
   08Dec2026 - Alternate and PlayAgain   
   09Dec2026 - Font&Web 
   11Dec2026 - High Scores
   13Dec2026 - v1.0.1 - Extra bottom space for scores table (device nav bar)
*/
part of 'screens.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = SettingsService.soundEnabled;
  bool _useLastConfig = SettingsService.useLastConfig;
  bool _alternateFirstPlayer = SettingsService.alternateFirstPlayer;
  bool _playAgainOnMatch = SettingsService.playAgainOnMatch;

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
                  Text('Settings', style: TextStyle(fontSize: 20)),
                ],
              ),
            ),
          ),
          leadingWidth: 140,
        ),
        body: ListView(
          padding: const EdgeInsets.all(32),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sound Effects', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              subtitle: const Padding(
                padding: EdgeInsets.only(left: 20),
                child: Text('Enable all sound effects'),
              ),
              value: _soundEnabled,
              onChanged: (v) async {
                await SettingsService.setSoundEnabled(v);
                setState(() => _soundEnabled = v);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Remember last setup', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              subtitle: const Padding(
                padding: EdgeInsets.only(left: 20),
                child: Text('Restore the last used Mode/Difficulty/Size/Set'),
              ),
              value: _useLastConfig,
              onChanged: (v) async {
                await SettingsService.setUseLastConfig(v);
                setState(() => _useLastConfig = v);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Alternate who plays first', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              subtitle: const Padding(
                padding: EdgeInsets.only(left: 20),
                child: Text('In 2Players mode, switch starting player each game'),
              ),
              value: _alternateFirstPlayer,
              onChanged: WebLimits.isLimited
                  ? (_) => WebLimits.showTemporaryBanner(context)
                  : (v) async {
                      await SettingsService.setAlternateFirstPlayer(v);
                      setState(() => _alternateFirstPlayer = v);
                    },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('On match, play again', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              subtitle: const Padding(
                padding: EdgeInsets.only(left: 20),
                child: Text('In 2Players mode, same player continues after match'),
              ),
              value: _playAgainOnMatch,
              onChanged: WebLimits.isLimited
                  ? (_) => WebLimits.showTemporaryBanner(context)
                  : (v) async {
                      await SettingsService.setPlayAgainOnMatch(v);
                      setState(() => _playAgainOnMatch = v);
                    },
            ),
            const SizedBox(height: 20),
            const Text('Last selection', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: FutureBuilder<GameConfig?>(
                future: SettingsService.loadLastConfig(),
                builder: (context, snapshot) {
                  final config = snapshot.data;
                  if (config == null) {
                    return const Text('No previous game yet', style: TextStyle(color: Colors.grey));
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow('Mode', config.mode == GameMode.solo ? 'Solo' : '2 Players'),
                      _infoRow('Difficulty', _capitalize(config.difficulty.name)),
                      _infoRow('Size', _capitalize(config.gridSize.name)),
                      _infoRow('Set', config.imageSet.name),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            const Text('High Scores (Size x Difficulty)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: FutureBuilder<Map<String, Map<String, int>>>(
                future: SettingsService.getHighScores(),
                builder: (context, snapshot) {
                  final scores = snapshot.data ?? {};
                  if (scores.isEmpty) {
                    return const Text('No scores yet. Play some games!', style: TextStyle(color: Colors.grey));
                  }
                  return Column(
                    children: [
                      _scoreHeader(),
                      ...GridSize.values.map((s) => _scoreRow(s, scores)),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.w500))),
          Text(value),
        ],
      ),
    );
  }

  Widget _scoreHeader() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              'Mode',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text('Easy', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 2),
                Text('🙋🏻  🤼', textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text('Medium', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 2),
                Text('🙋🏻  🤼', textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text('Hard', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 2),
                Text('🙋🏻  🤼', textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreRow(GridSize size, Map<String, Map<String, int>> scores) {
    String key(Difficulty d) => '${size.name}_${d.name}';

    String format(Difficulty d) {
      final entry = scores[key(d)];
      if (entry == null) return '–    –';
      final solo = (entry['solo'] ?? 0) == 0 ? '–' : entry['solo'].toString();
      final hotseat = (entry['hotseat'] ?? 0) == 0 ? '–' : entry['hotseat'].toString();
      // Pad so both values occupy roughly the same visual space
      return '${solo.padLeft(2)}  ${hotseat.padLeft(2)}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              _capitalize(size.name),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(format(Difficulty.easy), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'monospace'))),
          Expanded(child: Text(format(Difficulty.medium), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'monospace'))),
          Expanded(child: Text(format(Difficulty.hard), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'monospace'))),
        ],
      ),
    );
  }

  String _capitalize(String s) => s[0].toUpperCase() + s.substring(1);
}
