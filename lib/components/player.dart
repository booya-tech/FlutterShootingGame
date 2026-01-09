import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:shooting_game/components/laser.dart';
import 'package:shooting_game/my_game.dart';
import 'package:flutter/services.dart';

class Player extends SpriteComponent with HasGameReference<MyGame>, KeyboardHandler {
  bool _isShooting = false;
  final double _fireCooldown = 0.2;
  double _elapseFireTime = 0.0;
  final Vector2 _keyboardMovement = Vector2.zero();

  @override
  FutureOr<void> onLoad() async {
    sprite = await game.loadSprite("player_blue_on0.png");

    size *= 0.3;

    return super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);
    // combine the joystick input with the keyboard movement
    final Vector2 movement = game.joystick.relativeDelta + _keyboardMovement;
    position += movement.normalized() * 200 * dt;

    _handleScreenBounds();

    // perform the shooting logic
    _elapseFireTime += dt;
    if (_isShooting && _elapseFireTime >= _fireCooldown) {
      _fireLaser();
      _elapseFireTime = 0.0;
    }
  }

  void _handleScreenBounds() {
    final double screenWidth = game.size.x;
    final double screenHeight = game.size.y;

    // prevent the play from going off the top of bottom edges
    position.y = clampDouble(
        position.y,
        size.y / 2,
        screenHeight - size.y / 2
    );
    // perform wraparound if the play goes over the left or right edge
    if (position.x < 0) {
      position.x = screenWidth;
    } else if (position.x > screenWidth) {
      position.x = 0;
    }
  }

  void startShooting() {
    _isShooting = true;
  }

  void stopShooting() {
    _isShooting = false;
  }

  void _fireLaser() {
    game.add(Laser(position: position.clone() + Vector2(0, -size.y / 2)));
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _keyboardMovement.x = 0;
    _keyboardMovement.x += keysPressed.contains(LogicalKeyboardKey.arrowLeft) ? -1 : 0;
    _keyboardMovement.x += keysPressed.contains(LogicalKeyboardKey.arrowRight) ? 1 : 0;
    _keyboardMovement.y = 0;
    _keyboardMovement.y += keysPressed.contains(LogicalKeyboardKey.arrowUp) ? -1 : 0;
    _keyboardMovement.y += keysPressed.contains(LogicalKeyboardKey.arrowDown) ? 1 : 0;
    return super.onKeyEvent(event, keysPressed);
  }
}
