import 'dart:ui';
import 'package:flutter/foundation.dart';
import '../../utils/constants.dart';
import 'game_state.dart';

class Point {
  final int x;
  final int y;

  const Point(this.x, this.y);

  @override
  bool operator ==(Object other) {
    return other is Point && other.x == x && other.y == y;
  }

  @override
  int get hashCode => x.hashCode ^ y.hashCode;
}

class Snake {
  List<Point> body;
  List<Point> prevBody = []; // For interpolation
  Direction direction;
  Direction? nextDirection; 

  Snake({required this.body, required this.direction}) {
     prevBody = List.from(body);
  }

  factory Snake.initial(int startX, int startY, int length) {
    List<Point> initialBody = [];
    for (int i = 0; i < length; i++) {
      initialBody.add(Point(startX, startY + i));
    }
    return Snake(body: initialBody, direction: Direction.up);
  }

  void updateDirection() {
      // Apply buffered direction
      direction = nextDirection ?? direction;
      // Keep nextDirection in case we speed up or to prevent overrides? 
      // Usually we want to clear it or keep it? 
      // Actually, if we consumed it, we shouldn't consume it again?
      // But it's just state.
  }

  void move(Point newHead, bool grow) {
    prevBody = List.from(body); // Save current state
    body.insert(0, newHead);
    if (!grow) {
      body.removeLast();
    }
    // Direction update moved to separate method
  }
  
  void setDirection(Direction newDir) {
      if ((direction == Direction.up && newDir == Direction.down) ||
          (direction == Direction.down && newDir == Direction.up) ||
          (direction == Direction.left && newDir == Direction.right) ||
          (direction == Direction.right && newDir == Direction.left)) {
        return;
      }
      nextDirection = newDir;
  }

  bool checkSelfCollision() {
      final head = body.first;
      for (int i = 1; i < body.length; i++) {
          if (body[i] == head) {
            return true;
          }
      }
      return false;
  }
}
