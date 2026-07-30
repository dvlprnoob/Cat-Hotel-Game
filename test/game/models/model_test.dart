import 'package:cat_hotel_rush/game/config/level_config.dart';
import 'package:cat_hotel_rush/game/enums/cat_state.dart';
import 'package:cat_hotel_rush/game/enums/service_type.dart';
import 'package:cat_hotel_rush/game/models/cat_model.dart';
import 'package:cat_hotel_rush/game/models/facility_model.dart';
import 'package:cat_hotel_rush/game/models/game_session_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CatModel', () {
    test('clamps patience and becomes angry when patience runs out', () {
      final cat = CatModel(
        id: 'cat-1',
        name: 'Milo',
        requestedService: ServiceType.feeding,
        variant: 'orange',
        patience: 120,
      );

      expect(cat.patience, 100);

      cat.reducePatience(100);

      expect(cat.patience, 0);
      expect(cat.state, CatState.angry);
      expect(cat.canBeSelected, isFalse);
    });

    test('follows the valid service state transitions', () {
      final cat = CatModel(
        id: 'cat-2',
        name: 'Luna',
        requestedService: ServiceType.playing,
        variant: 'white',
      );

      expect(cat.select(), isTrue);
      expect(cat.startService(), isTrue);
      expect(cat.completeService(), isTrue);
      expect(cat.state, CatState.completed);
    });
  });

  test('FacilityModel only accepts one cat at a time', () {
    final facility = FacilityModel(
      id: 'food-1',
      serviceType: ServiceType.feeding,
    );

    expect(facility.assignCat('cat-1'), isTrue);
    expect(facility.assignCat('cat-2'), isFalse);

    facility.releaseCat();

    expect(facility.isAvailable, isTrue);
  });

  test('GameSessionModel uses values from its level', () {
    final session = GameSessionModel(level: LevelConfig.levelOne);

    expect(session.remainingTime, const Duration(seconds: 90));
    expect(session.targetCoins, 150);
    expect(session.hasReachedTarget, isFalse);
    expect(session.isTimeUp, isFalse);
  });
}
