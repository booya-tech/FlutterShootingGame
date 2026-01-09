import 'dart:async';
import 'dart:math';
import 'package:flame/components.dart';
import 'package:shooting_game/my_game.dart';

class Asteriod extends SpriteComponent with HasGameReference<MyGame> {
  final Random _random = Random();
  static const double _maxSize = 120;
  late Vector2 _velocity;
  late double _spinSpeed;

  Asteriod({required super.position, double size = _maxSize})
      : super(
      size: Vector2.all(size),
      anchor: Anchor.center,
      priority: -1
  ) {
    _velocity = _generateVelocity();
    _spinSpeed = _random.nextDouble() * 0.75 - 0.75;
  }

  @override
  FutureOr<void> onLoad() async {
    final int imageNum = _random.nextInt(3) + 1; // nextInt(3) only gets 0, 1, 2
    sprite = await game.loadSprite('asteroid$imageNum.png');

    return super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);

    position += _velocity * dt;

    _handleScreenBounds();

    angle += _spinSpeed * dt;
  }
  
  Vector2 _generateVelocity() {
    final double forceFactor = _maxSize / size.x;

    return Vector2(
        _random.nextDouble() * 120 - 60,
        100 + _random.nextDouble() * 50,
    ) * forceFactor;
  }

  void _handleScreenBounds() {
    // remove the asteroid from the game if it goes below the bottom
    if (position.y > game.size.y + size.y / 2) {
      removeFromParent();
    }

    // perform wraparound if the asteroid goes over the left or right edge
    final double screenWidth = game.size.x;
    if (position.x < -size.x / 2) {
      position.x = screenWidth + size.x / 2;
    } else if (position.x > screenWidth + size.x / 2) {
      position.x = -size.x / 2;
    }
  }
}