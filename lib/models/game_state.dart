enum GameMode {
  classic,
  borderBox,
  maze,
}

enum Difficulty {
  easy,
  medium,
  hard,
}

enum Direction {
  up,
  down,
  left,
  right,
}

class GameSettings {
  final bool bgmEnabled;
  final bool sfxEnabled;
  final bool hapticsEnabled;

  const GameSettings({
    this.bgmEnabled = true,
    this.sfxEnabled = true,
    this.hapticsEnabled = true,
  });

  GameSettings copyWith({
    bool? bgmEnabled,
    bool? sfxEnabled,
    bool? hapticsEnabled,
  }) {
    return GameSettings(
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
