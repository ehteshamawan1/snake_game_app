import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/audio_manager.dart';
import '../utils/prefs_manager.dart';
import '../models/game_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late GameSettings _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _settings = await PrefsManager.getSettings();
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _toggleBgm(bool value) async {
    final newSettings = _settings.copyWith(bgmEnabled: value);
    await PrefsManager.saveSettings(newSettings);
    AudioManager().setSettings(newSettings.bgmEnabled, newSettings.sfxEnabled);
    setState(() {
        _settings = newSettings;
    });
  }

  Future<void> _toggleSfx(bool value) async {
    final newSettings = _settings.copyWith(sfxEnabled: value);
    await PrefsManager.saveSettings(newSettings);
    AudioManager().setSettings(newSettings.bgmEnabled, newSettings.sfxEnabled);
    setState(() {
        _settings = newSettings;
    });
  }

  Future<void> _toggleHaptics(bool value) async {
    final newSettings = _settings.copyWith(hapticsEnabled: value);
    await PrefsManager.saveSettings(newSettings);
    setState(() {
        _settings = newSettings;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.textDark,
      ),
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              children: [
                _buildSwitchTile('Background Music', _settings.bgmEnabled, _toggleBgm),
                const Divider(),
                _buildSwitchTile('Sound Effects', _settings.sfxEnabled, _toggleSfx),
                const Divider(),
                _buildSwitchTile('Vibration', _settings.hapticsEnabled, _toggleHaptics),
              ],
            ),
    );
  }

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primaryGreen,
    );
  }
}
