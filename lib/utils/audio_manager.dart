import 'package:audioplayers/audioplayers.dart';
import 'constants.dart';

class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool _sfxEnabled = true;
  bool _bgmEnabled = true;

  Future<void> init() async {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
  }

  void setSettings(bool bgm, bool sfx) {
      _bgmEnabled = bgm;
      _sfxEnabled = sfx;
      
      if (!_bgmEnabled) {
          _bgmPlayer.stop();
      } else {
          playBgm();
      }
  }

  Future<void> playBgm() async {
    if (_bgmEnabled && _bgmPlayer.state != PlayerState.playing) {
      await _bgmPlayer.play(AssetSource(Assets.audioBgm.replaceFirst('assets/', '')));
    }
  }
  
  Future<void> stopBgm() async {
      await _bgmPlayer.stop();
  }

  Future<void> playMunch() async {
    if (_sfxEnabled) {
      // Create a new player for overlapping SFX? Or just one?
      // For rapid munching, one player might cut off. 
      // But typically snake isn't THAT fast.
       await _sfxPlayer.stop(); // Stop previous munch
       await _sfxPlayer.play(AssetSource(Assets.audioMunch.replaceFirst('assets/', '')));
    }
  }

  Future<void> playGameOver() async {
    if (_sfxEnabled) {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(Assets.audioGameOver.replaceFirst('assets/', '')));
    }
  }
}
