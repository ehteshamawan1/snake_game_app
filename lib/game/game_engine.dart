import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/game_state.dart';
import '../models/snake.dart';
import '../utils/audio_manager.dart';
import '../utils/prefs_manager.dart';

class GameEngine extends ChangeNotifier {
  final int rows;
  final int columns;
  final GameMode gameMode;
  final Difficulty difficulty;

  late Snake snake;
  Point? food;
  List<Point> obstacles = [];
  int score = 0;
  bool isGameOver = false;
  bool isPlaying = false;
  Timer? _gameLoop;

  GameEngine({
    required this.rows,
    required this.columns,
    required this.gameMode,
    required this.difficulty,
  }) {
    _initGame();
  }

  void _initGame() {
    int startLength = difficulty == Difficulty.hard ? 5 : 3;
    snake = Snake.initial(columns ~/ 2, rows ~/ 2, startLength);
    score = 0;
    isGameOver = false;
    isPlaying = false;
    obstacles = [];

    if (gameMode == GameMode.maze) {
      _generateObstacles();
    }
    _spawnFood();
  }

  void startGame() {
    if (isPlaying) return;
    isPlaying = true;
    isGameOver = false;
    _scheduleNextTick();
    notifyListeners();
  }

  void pauseGame() {
    isPlaying = false;
    _gameLoop?.cancel();
    notifyListeners();
  }

  void _scheduleNextTick() {
    _gameLoop?.cancel();
    int durationMs;
    switch (difficulty) {
      case Difficulty.easy: durationMs = 200; break;
      // medium and hard made slightly slower to allow animation to finish smoothly
      case Difficulty.medium: durationMs = 150; break; 
      case Difficulty.hard: durationMs = 90; break;
    }
    _gameLoop = Timer(Duration(milliseconds: durationMs), _update);
  }

  // forceUpdate removed to prevent animation jitter. 
  // Input latency fixed by applying direction change immediately in _update loop.

  void _update() {
    if (isGameOver) return;
    
    _scheduleNextTick();

    // Apply direction change BEFORE calculating move to ensure "instant" turn on next block
    snake.updateDirection();

    Point head = snake.body.first;
    Point newHead;

    switch (snake.direction) {
      case Direction.up:    newHead = Point(head.x, head.y - 1); break;
      case Direction.down:  newHead = Point(head.x, head.y + 1); break;
      case Direction.left:  newHead = Point(head.x - 1, head.y); break;
      case Direction.right: newHead = Point(head.x + 1, head.y); break;
    }

    // Check Wall Collisions
    if (gameMode == GameMode.borderBox) {
        if (newHead.x < 0 || newHead.x >= columns || newHead.y < 0 || newHead.y >= rows) {
            _gameOver();
            return;
        }
    } else {
        // Wrap around
        if (newHead.x < 0) {
          newHead = Point(columns - 1, newHead.y);
        } else if (newHead.x >= columns) {
          newHead = Point(0, newHead.y);
        }
        
        if (newHead.y < 0) {
          newHead = Point(newHead.x, rows - 1);
        } else if (newHead.y >= rows) {
          newHead = Point(newHead.x, 0);
        }
    }
    
    // Check Obstacle Collision
    if (gameMode == GameMode.maze) {
        if (obstacles.contains(newHead)) {
            _gameOver();
            return;
        }
    }

    // Check Self Collision
    if (snake.body.contains(newHead) && newHead != snake.body.last) {
         _gameOver();
         return;
    }

    bool grow = false;
    if (newHead == food) {
        grow = true;
        score += 10;
        AudioManager().playMunch();
        _spawnFood();
    }

    snake.move(newHead, grow);

    if (snake.checkSelfCollision()) {
        _gameOver();
    }

    notifyListeners();
  }

  void _gameOver() {
    isGameOver = true;
    pauseGame();
    AudioManager().playGameOver();
    PrefsManager.saveHighScore(gameMode, difficulty, score);
    notifyListeners();
  }

  void _spawnFood() {
    final random = Random();
    while (true) {
      int x = random.nextInt(columns);
      int y = random.nextInt(rows);
      Point p = Point(x, y);
      if (!snake.body.contains(p) && !obstacles.contains(p)) {
        food = p;
        break;
      }
    }
  }

  void _generateObstacles() {
     final random = Random();
     int numObstacles = (rows * columns * 0.05).toInt(); // 5% of grid
     for(int i=0; i<numObstacles; i++) {
         Point p = Point(random.nextInt(columns), random.nextInt(rows));
         // Don't spawn near center (snake start)
         if ((p.x - columns ~/ 2).abs() > 2 || (p.y - rows ~/ 2).abs() > 2) {
             obstacles.add(p);
         }
     }
  }

  void setDirection(Direction dir) {
      snake.setDirection(dir);
  }
  
  void restart() {
      _gameLoop?.cancel();
      _initGame();
      startGame();
  }
  
  @override
  void dispose() {
      _gameLoop?.cancel();
      super.dispose();
  }
}
