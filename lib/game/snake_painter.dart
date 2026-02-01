import 'package:flutter/material.dart';
import 'game_engine.dart';
import '../models/game_state.dart';
import '../models/snake.dart'; 
import '../utils/constants.dart';
import 'dart:ui' as ui;

class SnakePainter extends CustomPainter {
  final GameEngine engine;
  final double animationValue;

  SnakePainter({
    required this.engine,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (engine.rows == 0 || engine.columns == 0) return;

    final cellWidth = size.width / engine.columns;
    final cellHeight = size.height / engine.rows;

    // Draw Obstacles
    final obstaclePaint = Paint()
      ..color = AppColors.stoneGray
      ..style = PaintingStyle.fill;
    
    for (var obstacle in engine.obstacles) {
      _drawObstacle(canvas, obstacle, cellWidth, cellHeight, obstaclePaint);
    }

    // Draw Food
    if (engine.food != null) {
        _drawFood(canvas, engine.food!, cellWidth, cellHeight);
    }

    // Draw Snake
    _drawSnake(canvas, cellWidth, cellHeight);
  }
  
  void _drawSnake(Canvas canvas, double w, double h) {
      final snake = engine.snake;
      final count = snake.body.length;
      final prevCount = snake.prevBody.length;
      
      final paint = Paint()
          ..color = AppColors.snakeBody
          ..style = PaintingStyle.fill;
      
      for (int i = 0; i < count; i++) {
        double startX, startY;
        
        // Interpolation Logic
        if (i < prevCount) {
            startX = snake.prevBody[i].x.toDouble();
            startY = snake.prevBody[i].y.toDouble();
        } else {
            // New tail segment spawns from last tail
            startX = snake.prevBody.last.x.toDouble();
            startY = snake.prevBody.last.y.toDouble();
        }
        
        double endX = snake.body[i].x.toDouble();
        double endY = snake.body[i].y.toDouble();
        
        // Handle Wrap visually (don't interpolate across screen)
        if ((startX - endX).abs() > 1.5 || (startY - endY).abs() > 1.5) {
             startX = endX;
             startY = endY;
        }

        double currX = startX + (endX - startX) * animationValue;
        double currY = startY + (endY - startY) * animationValue;
        
        bool isHead = i == 0;
        
        if (isHead) {
            _drawHead(canvas, currX, currY, w, h);
        } else {
             // Inflate slightly to connect
             canvas.drawRRect(
                 RRect.fromRectAndRadius(
                     Rect.fromLTWH(currX * w, currY * h, w, h).inflate(1.0), 
                     const Radius.circular(8.0)
                 ), 
                 paint
             );
        }
      }
  }

  void _drawHead(Canvas canvas, double x, double y, double w, double h) {
      final rect = Rect.fromLTWH(x * w, y * h, w, h);
      final paint = Paint()..color = AppColors.snakeHead;
      
      // Draw Head
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12.0)), paint);
      
      // Eyes
      final eyeWhite = Paint()..color = Colors.white;
      final eyePupil = Paint()..color = AppColors.textDark;
      
      double eyeOffsetX = w * 0.25;
      double eyeOffsetY = h * 0.25;
      double eyeRadius = w * 0.12;
      
      // Left Eye
      canvas.drawCircle(Offset(rect.center.dx - eyeOffsetX, rect.center.dy - eyeOffsetY), eyeRadius, eyeWhite);
      canvas.drawCircle(Offset(rect.center.dx - eyeOffsetX, rect.center.dy - eyeOffsetY), eyeRadius/2, eyePupil);

      // Right Eye
      canvas.drawCircle(Offset(rect.center.dx + eyeOffsetX, rect.center.dy - eyeOffsetY), eyeRadius, eyeWhite);
      canvas.drawCircle(Offset(rect.center.dx + eyeOffsetX, rect.center.dy - eyeOffsetY), eyeRadius/2, eyePupil);
      
      // Blush
      final blush = Paint()..color = Colors.pink.withOpacity(0.4);
      canvas.drawCircle(Offset(rect.center.dx - eyeOffsetX - 2, rect.center.dy + 5), 5, blush);
      canvas.drawCircle(Offset(rect.center.dx + eyeOffsetX + 2, rect.center.dy + 5), 5, blush);
  }

  void _drawFood(Canvas canvas, Point p, double w, double h) {
      final rect = Rect.fromLTWH(p.x * w, p.y * h, w, h);
      // Apple Body
      canvas.drawCircle(rect.center + const Offset(0, 2), w * 0.35, Paint()..color = AppColors.appleRed);
      // Leaf
      final path = Path();
      path.moveTo(rect.center.dx, rect.top + 5);
      path.quadraticBezierTo(rect.center.dx + 10, rect.top, rect.center.dx + 10, rect.top + 10);
      path.quadraticBezierTo(rect.center.dx, rect.top + 15, rect.center.dx, rect.top + 5);
      canvas.drawPath(path, Paint()..color = AppColors.primaryGreen);
  }
  
  void _drawObstacle(Canvas canvas, Point p, double w, double h, Paint paint) {
       final rect = Rect.fromLTWH(p.x * w, p.y * h, w, h).deflate(2);
       canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), paint);
       // Sleepy eyes
       final path = Path();
       path.moveTo(rect.center.dx - 10, rect.center.dy);
       path.quadraticBezierTo(rect.center.dx - 5, rect.center.dy + 5, rect.center.dx, rect.center.dy);
       canvas.drawPath(path, Paint()..color = AppColors.textDark ..style = PaintingStyle.stroke ..strokeWidth = 2.0);
       
       final path2 = Path();
       path2.moveTo(rect.center.dx + 5, rect.center.dy);
       path2.quadraticBezierTo(rect.center.dx + 10, rect.center.dy + 5, rect.center.dx + 15, rect.center.dy);
       canvas.drawPath(path2, Paint()..color = AppColors.textDark ..style = PaintingStyle.stroke ..strokeWidth = 2.0);
  }

  @override
  bool shouldRepaint(covariant SnakePainter oldDelegate) {
     return true; 
  }
}
