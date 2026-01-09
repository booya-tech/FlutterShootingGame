import 'dart:async';
import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:shooting_game/components/asteriod.dart';
import 'package:shooting_game/components/shoot_button.dart';
import 'components/player.dart';

class MyGame extends FlameGame with HasKeyboardHandlerComponents {
  late Player player;
  late JoystickComponent joystick;
  late SpawnComponent _asteriodSpawner;
  final Random _random = Random();
  late ShootButton _shootButton;

  @override
  FutureOr<void> onLoad() async {
    await Flame.device.fullScreen();
    await Flame.device.setPortrait();

    startGame();

    return super.onLoad();
  }

  void startGame() async {
    await _createJoystick();
    await _createPlayer();
    _createShootButton();
    _createAsteriodSpawner();
  }

  void _createShootButton() {
    _shootButton = ShootButton()
    ..anchor = Anchor.bottomRight
    ..position = Vector2(size.x - 20, size.y - 20)
    ..priority = 10;
    add(_shootButton);
  }

  Future<void> _createPlayer() async {
    player = Player()
      ..anchor = Anchor.center
      ..position = Vector2(size.x / 2, size.y * 0.8);
    add(player);
  }

  Future<void> _createJoystick() async {
    joystick = JoystickComponent(
        knob: SpriteComponent(
          sprite: await loadSprite("joystick_knob.png"),
          size: Vector2.all(50),
        ),
        background: SpriteComponent(
          sprite: await loadSprite("joystick_background.png"),
          size: Vector2.all(100),
        ),
        anchor: Anchor.bottomLeft,
        position: Vector2(20, size.y - 20),
        priority: 10,
    );
    add(joystick);
  }

  void _createAsteriodSpawner() {
    _asteriodSpawner = SpawnComponent.periodRange(
        factory: (index) => Asteriod(position: _generateSpawnPosition()),
        minPeriod: 0.7,
        maxPeriod: 1.2,
        selfPositioning: true,
    );
    add(_asteriodSpawner);
  }

  Vector2 _generateSpawnPosition() {
    // 10px from left and right at above the edge of the screen
    return Vector2(
      10 + _random.nextDouble() * (size.x - 10 * 2),
      - 100,
    );
  }
}