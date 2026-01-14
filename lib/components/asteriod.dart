import 'dart:async';
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'package:shooting_game/components/explosion.dart';
import 'package:shooting_game/my_game.dart';

class Asteriod extends SpriteComponent with HasGameReference<MyGame> {
  final Random _random = Random();
  static const double _maxSize = 120;
  late Vector2 _velocity;
  final _originalVelocity = Vector2.zero();
  bool _isKnockedBack = false;
  late double _spinSpeed;
  final double _maxHealth = 3;
  late double _health;

  Asteriod({required super.position, double size = _maxSize})
      : super(
      size: Vector2.all(size),
      anchor: Anchor.center,
      priority: -1
  ) {
    _velocity = _generateVelocity();
    _originalVelocity.setFrom(_velocity);
    _spinSpeed = _random.nextDouble() * 0.75 - 0.75;
    _health = size / _maxSize * _maxHealth; // health is based on the size of the asteroid

    add(CircleHitbox(collisionType: CollisionType.passive));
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

  void takeDamage() {
    game.audioManager.playSound('hit');
    _health--;

    if (_health <= 0) {
      game.incrementScore(2);
      removeFromParent();
      _createExplosion();
      _splitAsteriod();
    } else {
      game.incrementScore(1);
      _flashWhite();
      _applyKnockback();
    }
  }

  void _flashWhite() {
    final ColorEffect flashEffect = ColorEffect(
      const Color.fromRGBO(255, 255, 255, 1.0), 
        EffectController(
          duration: 0.1,
          alternate: true, // flash back and forth
          curve: Curves.easeInOut,
        )
    );
    add(flashEffect);
  }

  void _applyKnockback() {
    if (_isKnockedBack) return;

    _isKnockedBack = true;
    _velocity.setZero();    

    final MoveByEffect knockbackEffect = MoveByEffect(
      Vector2(0, -20),
      EffectController(duration: 0.1),
      onComplete: () {
        _restoreVelocity();
      },
    );
    add(knockbackEffect);
  }

  void _restoreVelocity() {
    _velocity.setFrom(_originalVelocity);

    _isKnockedBack = false;
  }

  void _createExplosion() {
    final Explosion explosion = Explosion(
      position: position.clone(),
      explosionSize: size.x,
      explosionType: ExplosionType.dust,
    );
    game.add(explosion);
  }

  void _splitAsteriod() {
    if (size.x <= _maxSize / 3 ) return;

    for (int i = 0; i < 3; i++) {
      final Asteriod fragment = Asteriod(
        position: position.clone(),
        size: size.x - _maxSize / 3,
      );
      game.add(fragment);
    }
  }
}