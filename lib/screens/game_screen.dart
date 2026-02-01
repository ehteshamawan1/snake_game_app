import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import '../utils/constants.dart';
import '../game/game_engine.dart';
import '../game/snake_painter.dart';
import '../models/game_state.dart';
import '../models/snake.dart'; 
import '../utils/prefs_manager.dart';

class GameScreen extends StatefulWidget {
  final GameMode gameMode;
  const GameScreen({super.key, required this.gameMode});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  GameEngine? _engine;
  Difficulty _difficulty = Difficulty.medium; 
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
         _showDifficultyDialog();
    });
  }

  void _startGame(Difficulty difficulty) {
      setState(() {
          _difficulty = difficulty;
      });
  }

  void _initEngine(int rows, int cols) {
      _engine = GameEngine(
          rows: rows,
          columns: cols,
          gameMode: widget.gameMode,
          difficulty: _difficulty,
      );
      _engine!.addListener(_onGameStateChanged);
      _engine!.startGame();
      
      int durationMs;
      switch (_difficulty) {
        case Difficulty.easy: durationMs = 200; break;
        case Difficulty.medium: durationMs = 150; break;
        case Difficulty.hard: durationMs = 90; break;
      }
      _controller.duration = Duration(milliseconds: durationMs);
  }

  void _onGameStateChanged() {
      if (!mounted) {
        return;
      }
      
      if (_engine!.isPlaying && !_engine!.isGameOver) {
          _controller.forward(from: 0.0);
      }

      setState(() {});
      
      if (_engine!.isGameOver) {
          _showGameOverDialog();
          if (_difficulty != Difficulty.easy) {
               Vibration.hasVibrator().then((has) {
                   if (has == true) {
                       Vibration.vibrate(); 
                   }
               });
          }
      }
  }

  Future<void> _showDifficultyDialog() async {
      final difficulty = await showDialog<Difficulty>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
              title: const Text('Select Difficulty'),
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: Difficulty.values.map((d) => ListTile(
                      title: Text(d.name.toUpperCase()),
                      onTap: () => Navigator.pop(context, d),
                  )).toList(),
              ),
          ),
      );
      if (difficulty != null) {
          _startGame(difficulty);
      } else {
          Navigator.pop(context);
      }
  }

  void _showGameOverDialog() {
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
              title: const Text('Game Over!'),
              content: Text('Score: ${_engine!.score}'), 
              actions: [
                  TextButton(
                      onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                      },
                      child: const Text('Menu'),
                  ),
                  TextButton(
                      onPressed: () {
                          Navigator.pop(context);
                          _engine!.restart();
                      },
                      child: const Text('Restart'),
                  ),
              ],
          ),
      );
  }

  @override
  void dispose() {
    _engine?.removeListener(_onGameStateChanged);
    _engine?.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleGesture(DragEndDetails details) {
      if (_engine == null || _engine!.isGameOver) {
        return;
      }
      
      final velocity = details.velocity.pixelsPerSecond;
      // No forceUpdate here to ensure smooth animation continuity.
      // Logic bug (1-tick delay) fixed in GameEngine.
      
      if (velocity.dx.abs() > velocity.dy.abs()) {
          if (velocity.dx > 0) {
              _engine!.setDirection(Direction.right);
          } else {
              _engine!.setDirection(Direction.left);
          }
      } else {
          if (velocity.dy > 0) {
              _engine!.setDirection(Direction.down);
          } else {
              _engine!.setDirection(Direction.up);
          }
      }
  }

  @override
  Widget build(BuildContext context) {
    if (_difficulty == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator())); 
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.textDark), 
                      onPressed: () => Navigator.pop(context)
                  ),
                  Text('Score: ${_engine?.score ?? 0}', 
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark)
                  ),
                  IconButton(
                      icon: Icon(_engine?.isPlaying == true ? Icons.pause : Icons.play_arrow, color: AppColors.textDark),
                      onPressed: () {
                          if (_engine?.isPlaying == true) {
                              _engine?.pauseGame();
                          } else {
                              _engine!.startGame();
                          }
                          setState(() {});
                      },
                  ),
                ],
              ),
            ),
            
            // Game Board
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                   const int fixedCols = 15;
                   final double cellSize = constraints.maxWidth / fixedCols;
                   final int rows = (constraints.maxHeight / cellSize).floor();
                   
                   if (_engine == null) {
                       Future.microtask(() => _initEngine(rows, fixedCols));
                       return const Center(child: CircularProgressIndicator());
                   }

                   return GestureDetector(
                       onPanEnd: _handleGesture,
                       child: Container(
                           color: Colors.white,
                           alignment: Alignment.center,
                           child: AnimatedBuilder(
                               animation: _controller,
                               builder: (context, child) {
                                   return CustomPaint(
                                       size: Size(constraints.maxWidth, rows * cellSize),
                                       painter: SnakePainter(
                                           engine: _engine!,
                                           animationValue: _controller.value,
                                       ),
                                   );
                               },
                           ),
                       ),
                   );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
