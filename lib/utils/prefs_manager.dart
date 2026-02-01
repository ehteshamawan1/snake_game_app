import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_state.dart';

class PrefsManager {
    static const String _keySettingsBgm = 'settings_bgm';
    static const String _keySettingsSfx = 'settings_sfx';
    static const String _keySettingsHaptics = 'settings_haptics';

    static Future<void> saveHighScore(GameMode mode, Difficulty difficulty, int score) async {
        final prefs = await SharedPreferences.getInstance();
        final key = _getHighScoreKey(mode, difficulty);
        final currentHigh = prefs.getInt(key) ?? 0;
        if (score > currentHigh) {
            await prefs.setInt(key, score);
        }
    }

    static Future<int> getHighScore(GameMode mode, Difficulty difficulty) async {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getInt(_getHighScoreKey(mode, difficulty)) ?? 0;
    }

    static String _getHighScoreKey(GameMode mode, Difficulty difficulty) {
        return 'highscore_${mode.name}_${difficulty.name}';
    }

    static Future<void> saveSettings(GameSettings settings) async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_keySettingsBgm, settings.bgmEnabled);
        await prefs.setBool(_keySettingsSfx, settings.sfxEnabled);
        await prefs.setBool(_keySettingsHaptics, settings.hapticsEnabled);
    }

    static Future<GameSettings> getSettings() async {
        final prefs = await SharedPreferences.getInstance();
        return GameSettings(
            bgmEnabled: prefs.getBool(_keySettingsBgm) ?? true,
            sfxEnabled: prefs.getBool(_keySettingsSfx) ?? true,
            hapticsEnabled: prefs.getBool(_keySettingsHaptics) ?? true,
        );
    }
}
