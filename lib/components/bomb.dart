import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/widgets.dart';
import 'package:shooting_game/components/asteriod.dart';
import 'package:shooting_game/my_game.dart';

class Bomb extends SpriteComponent with HasGameReference<MyGame>, CollisionCallbacks {
  Bomb({required super.position})
    : super(size: Vector2.all(1), anchor: Anchor.center, priority: -1);

  @override
  FutureOr<void> onLoad() async {
    game.audioManager.playSound('fire');
    
    sprite = await game.loadSprite('bomb.png');

    add(CircleHitbox(isSolid: true)); // isSolid is true so the bomb can collide with other objects inside the bomb hit box

    add(
      SequenceEffect([
        SizeEffect.to(
          Vector2.all(800),
          EffectController(duration: 1.0, curve: Curves.easeInOut),
        ),
        OpacityEffect.fadeOut(EffectController(duration: 1.5)),
        RemoveEffect(),
      ]),
    );

    return super.onLoad();
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (other is Asteriod) {
      other.takeDamage();
    }
  }
}