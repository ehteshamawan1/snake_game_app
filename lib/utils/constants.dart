import 'package:flutter/material.dart';

class AppColors {
  // Pastel Palette
  static const Color primaryGreen = Color(0xFF86EFAC); // Light green
  static const Color secondaryGreen = Color(0xFF4ADE80); // Vibrating green
  static const Color background = Color(0xFFF0FDF4); // Very light mint
  static const Color snakeHead = Color(0xFF22C55E); // Stronger green
  static const Color snakeBody = Color(0xFF86EFAC); // Soft green
  static const Color appleRed = Color(0xFFFDA4AF); // Pastel pinkish red
  static const Color stoneGray = Color(0xFFCBD5E1); // Pastel gray
  static const Color textDark = Color(0xFF1E293B); // Slate 800
  static const Color accentYellow = Color(0xFFFDE047); // Pastel yellow
  static const Color menuButton = Color(0xFF67E8F9); // Cyan
}

class AppDimensions {
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  static const double borderRadius = 16.0;
  static const double borderSmall = 8.0;
}

class Assets {
  static const String appIcon = 'assets/images/app_icon.png'; // Launcher icon remains png
  static const String snakeHead = 'assets/images/head.svg';
  static const String snakeBody = 'assets/images/body.svg';
  static const String foodApple = 'assets/images/apple.svg';
  static const String obstacleStone = 'assets/images/stone.svg';

  static const String audioMunch = 'assets/audio/munch.wav';
  static const String audioGameOver = 'assets/audio/game_over.wav';
  static const String audioBgm = 'assets/audio/bgm.wav';
}
