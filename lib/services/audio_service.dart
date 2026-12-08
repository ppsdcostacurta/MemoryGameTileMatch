/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0   
   04Dec2026 - LoopPlayer
   06Dec2026 - Log 
*/

import 'package:audioplayers/audioplayers.dart';
import 'settings_service.dart';
import 'log_service.dart';

class _LoopPlayer {
  final AudioPlayer _player = AudioPlayer();
  final String _asset;
  final double _volume;
  bool _starting = false;

  _LoopPlayer(this._asset, this._volume);

  Future<void> start() async {
    if (!SettingsService.soundEnabled) return;
    if (_starting) return;
    _starting = true;
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_volume);
      await _player.play(AssetSource('sounds/$_asset'));
    } catch (e) {
      LogService.error('Audio', 'AbortError: $e');
    } finally {
      _starting = false;
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  Future<void> setVolume(double v) async {
    await _player.setVolume(v);
  }
}

class AudioService {
  static final AudioPlayer _sfxPlayer = AudioPlayer();
  static final List<AudioPlayer> _sfxPool = List.generate(4, (_) => AudioPlayer());
  static int _sfxIndex = 0;

  static final _LoopPlayer loopBGM = _LoopPlayer('bgm.wav', 0.5);
  static final _LoopPlayer loopWin = _LoopPlayer('win.wav', 1.0);

  static Future<void> _playSfx(String file) async {
    if (!SettingsService.soundEnabled) return;
    final player = _sfxPool[_sfxIndex];
    _sfxIndex = (_sfxIndex + 1) % _sfxPool.length;

    try {
      await player.stop();                     // clean previous sound on this player
      await player.play(AssetSource('sounds/$file'));
    } catch (e) {
      LogService.warn('Audio', 'Failed to play $file: $e');
    }
  }

  static Future<void> playFlip()    => _playSfx('flip.wav');
  static Future<void> playNomatch() => _playSfx('nomatch.wav');
  static Future<void> playMatch()   => _playSfx('match.wav');
  static Future<void> playWin()     => _playSfx('win.wav');
  static void playStart()           => _playSfx('start.wav');
  static void playPlay()            => _playSfx('play.wav');
  static void playRestart()         => _playSfx('restart.wav');
  static void playBack()            => _playSfx('back.wav');
  static void playPop()             => _playSfx('pop.wav');

  static Future<void> setVolume(double volume) async {
    await _sfxPlayer.setVolume(volume);
    await loopBGM.setVolume(volume);
    await loopWin.setVolume(volume);
  }

  // Wrappers so existing call sites (main menu etc.) continue to work
  static Future<void> playBgm() async => loopBGM.start();
  static Future<void> stopBgm() async => loopBGM.stop();

  static Future<void> playWinLoop() async => loopWin.start();
  static Future<void> stopWinLoop() async => loopWin.stop();
}

