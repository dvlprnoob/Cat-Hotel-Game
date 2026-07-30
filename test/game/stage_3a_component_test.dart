import 'package:cat_hotel_rush/game/cat_hotel_game.dart';
import 'package:cat_hotel_rush/game/config/level_config.dart';
import 'package:cat_hotel_rush/game/views/components/queue_area_component.dart';
import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CatHotelGame uses a fixed-resolution camera and injected level', () {
    final game = CatHotelGame(level: LevelConfig.levelThree);

    expect(game.camera.viewport, isA<FixedResolutionViewport>());
    expect(game.level, same(LevelConfig.levelThree));
  });

  test(
    'QueueAreaComponent provides four distinct positions inside its panel',
    () {
      final queue = QueueAreaComponent(
        position: Vector2(24, 94),
        size: Vector2(330, 602),
      );
      final positions = List.generate(
        QueueAreaComponent.capacity,
        queue.positionFor,
      );

      expect(positions.toSet(), hasLength(QueueAreaComponent.capacity));
      for (final position in positions) {
        expect(position.x, inInclusiveRange(24, 354));
        expect(position.y, inInclusiveRange(94, 696));
      }
    },
  );
}
