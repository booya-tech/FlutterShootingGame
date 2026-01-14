import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:shooting_game/my_game.dart';
import 'package:shooting_game/overlays/game_over_overlay.dart';
import 'package:shooting_game/overlays/title_overlay.dart';

void main() {
  final MyGame game = MyGame();
  
  runApp(
    GameWidget(
      game: game,
      overlayBuilderMap: {
        "GameOver": (context, MyGame game) => GameOverOverlay(game: game),
        "Title": (context, MyGame game) => TitleOverlay(game: game),
      },
      initialActiveOverlays: const ["Title"],
    ),
  );
}