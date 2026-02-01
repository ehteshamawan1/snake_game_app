import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../widgets/menu_button.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import '../models/game_state.dart'; // For passing initial state if needed

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo / Title
            Image.asset(
              Assets.appIcon,
              width: 150,
              height: 150,
            ),
            const SizedBox(height: AppDimensions.paddingXL),
            const Text(
              'Snake Game',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
                shadows: [
                  Shadow(
                    blurRadius: 4,
                    color: Colors.black12,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXL),
            
            // Play Button
            MenuButton(
              label: 'Play',
              icon: Icons.play_arrow_rounded,
              color: AppColors.secondaryGreen,
              onPressed: () {
                _showGameOptions(context);
              },
            ),
            
            // Settings Button
            MenuButton(
              label: 'Settings',
              icon: Icons.settings_rounded,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showGameOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select Mode', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              title: const Text('Classic Wrap'),
              leading: const Icon(Icons.loop),
              onTap: () => _startGame(context, GameMode.classic),
            ),
            ListTile(
              title: const Text('Border Box'),
              leading: const Icon(Icons.check_box_outline_blank),
              onTap: () => _startGame(context, GameMode.borderBox),
            ),
             ListTile(
              title: const Text('Maze'),
              leading: const Icon(Icons.grid_on),
              onTap: () => _startGame(context, GameMode.maze),
            ),
          ],
        ),
      ),
    );
  }

  void _startGame(BuildContext context, GameMode mode) {
    Navigator.pop(context); // Close sheet
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(gameMode: mode),
      ),
    );
  }
}
