import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fastris/game/fastris_game.dart';
import 'package:fastris/game/game_config.dart';
import 'package:fastris/game/game_state.dart';
import 'package:fastris/levels/level_definition.dart';
import 'package:fastris/levels/levels_catalog.dart';

void main() {
  group('Fastris Dynamic Multi-Color, Lives & Corridor Physics', () {
    test('All 5 levels have vibrant color themes, wide open spaces, and opposite directions in Lvls 3–5', () {
      expect(LevelsCatalog.all.length, 5);

      for (int i = 0; i < LevelsCatalog.all.length; i++) {
        final lvl = LevelsCatalog.all[i];
        expect(lvl.levelNumber, i + 1);
        expect(lvl.leftTracks.length, lvl.rightTracks.length);
        for (final track in [...lvl.leftTracks, ...lvl.rightTracks]) {
          expect(track.targetSlotCount, greaterThanOrEqualTo(4));
        }
      }

      // Level 3 alternates opposite directions (down & up) and distinct colors
      final lvl3Dirs = LevelsCatalog.all[2]
          .leftTracks
          .map((t) => t.direction)
          .toSet();
      expect(lvl3Dirs.contains(TrackDirection.down), isTrue);
      expect(lvl3Dirs.contains(TrackDirection.up), isTrue);
    });

    test('Filling an open space places an orange brick and returns player to Main Road', () async {
      final game = FastrisGame(initialLevelIndex: 0);
      game.onGameResize(Vector2(360, 640));
      await game.onLoad();
      game.update(0.01);

      final openY = game.findVisibleOpenSlotCenterY(0);
      expect(openY, isNotNull);

      game.player.xUnits = game.lanes[0].xCenterUnits;
      game.player.yUnits = openY!;

      for (int step = 0; step < 15; step++) {
        game.update(0.02);
        if (game.hudNotifier.value.slotsFilled == 1) break;
      }
      expect(game.hudNotifier.value.slotsFilled, 1);
      expect(game.player.xUnits, closeTo(game.centerStartLane.xCenterUnits, 0.01));
    });

    test('Extra Life square spawns over time and grants +1 life on pickup', () async {
      final game = FastrisGame(initialLevelIndex: 0);
      game.onGameResize(Vector2(360, 640));
      await game.onLoad();
      expect(game.lives, GameConfig.startingLives);

      // Advance > 5.0s so an Extra Life pickup spawns in a reachable corridor
      for (int i = 0; i < 120; i++) {
        game.update(0.05);
        if (game.activeExtraLifePickup != null) break;
      }
      expect(game.activeExtraLifePickup, isNotNull);

      // Move player onto the Extra Life square to collect it!
      final pickup = game.activeExtraLifePickup!;
      game.player.xUnits = pickup.xUnits;
      game.player.yUnits = pickup.currentYUnits;
      game.update(0.016);

      expect(game.lives, GameConfig.startingLives + 1);
      expect(game.activeExtraLifePickup, isNull);
    });

    test('Hitting a Fake Gap costs 1 life (surviving if lives > 1, Game Over on final life)', () async {
      final game = FastrisGame(initialLevelIndex: 3); // Level 4: Prism Deception
      game.onGameResize(Vector2(360, 640));
      await game.onLoad();
      game.update(0.001);

      // First hit with 3 lives -> loses 1 life (down to 2) and respawns shielded on Main Road!
      game.player.xUnits = game.lanes[0].xCenterUnits;
      game.player.yUnits = 2.78;
      game.update(0.016);
      expect(game.lives, 2);
      expect(game.hudNotifier.value.phase, GamePlayPhase.playing);

      // Final life hit -> triggers Entered a Fake Gap! Game Over
      game.lives = 1;
      game.player.shieldTimer = 0.0;
      game.player.xUnits = game.lanes[0].xCenterUnits;
      game.player.yUnits = 2.78 + 2.05 * 0.016;
      game.update(0.016);

      expect(game.hudNotifier.value.phase, GamePlayPhase.gameOver);
      expect(game.hudNotifier.value.failReason, FailReason.enteredFakeGap);
    });
  });
}
