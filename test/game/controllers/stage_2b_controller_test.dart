import 'dart:math';

import 'package:cat_hotel_rush/game/config/level_config.dart';
import 'package:cat_hotel_rush/game/controllers/cat_controller.dart';
import 'package:cat_hotel_rush/game/controllers/combo_controller.dart';
import 'package:cat_hotel_rush/game/controllers/facility_controller.dart';
import 'package:cat_hotel_rush/game/controllers/game_hud_controller.dart';
import 'package:cat_hotel_rush/game/controllers/level_controller.dart';
import 'package:cat_hotel_rush/game/controllers/selection_controller.dart';
import 'package:cat_hotel_rush/game/controllers/service_controller.dart';
import 'package:cat_hotel_rush/game/controllers/spawn_controller.dart';
import 'package:cat_hotel_rush/game/enums/cat_state.dart';
import 'package:cat_hotel_rush/game/enums/service_type.dart';
import 'package:cat_hotel_rush/game/models/cat_model.dart';
import 'package:cat_hotel_rush/game/models/facility_model.dart';
import 'package:cat_hotel_rush/game/models/game_session_model.dart';
import 'package:cat_hotel_rush/game/models/level_model.dart';
import 'package:cat_hotel_rush/game/models/player_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FacilityController', () {
    test('assigns one cat, releases it, and rejects a busy facility', () {
      final facility = FacilityModel(
        id: 'food',
        serviceType: ServiceType.feeding,
      );
      final controller = FacilityController([facility]);

      expect(controller.assignCat(facilityId: 'food', catId: 'cat-1'), isTrue);
      expect(controller.assignCat(facilityId: 'food', catId: 'cat-2'), isFalse);
      expect(controller.releaseFacility('food'), isTrue);
      expect(facility.isAvailable, isTrue);
    });

    test('facility upgrades shorten service duration up to level three', () {
      final facility = FacilityModel(
        id: 'clean',
        serviceType: ServiceType.cleaning,
      );
      final controller = FacilityController([facility]);

      expect(
        controller.serviceDuration(
          facilityId: facility.id,
          service: LevelConfig.cleaning,
        ),
        const Duration(seconds: 5),
      );
      expect(controller.upgradeFacility(facility.id), isTrue);
      expect(
        controller
            .serviceDuration(
              facilityId: facility.id,
              service: LevelConfig.cleaning,
            )
            .inMilliseconds,
        4250,
      );
      expect(controller.upgradeFacility(facility.id), isTrue);
      expect(controller.upgradeFacility(facility.id), isFalse);
      expect(
        controller
            .serviceDuration(
              facilityId: facility.id,
              service: LevelConfig.cleaning,
            )
            .inMilliseconds,
        3750,
      );
    });
  });

  group('SpawnController', () {
    test(
      'waits one second for first spawn and does not spawn while paused',
      () {
        final cats = CatController();
        final spawner = SpawnController(
          catController: cats,
          level: _shortLevel,
          random: Random(3),
        );

        spawner
          ..start()
          ..pause();
        expect(spawner.update(10), isEmpty);

        spawner.resume();
        expect(spawner.update(0.99), isEmpty);
        expect(spawner.update(0.01), hasLength(1));
      },
    );

    test('delays spawn when queue is full and respects total limit', () {
      final cats = CatController();
      final spawner = SpawnController(
        catController: cats,
        level: _shortLevel,
        random: Random(4),
      );
      spawner.start();

      expect(spawner.update(1), hasLength(1));
      expect(spawner.update(10), isEmpty);
      expect(spawner.totalSpawned, 1);

      cats.removeCat(cats.cats.first.id);
      expect(spawner.update(0.5), hasLength(1));
      cats.removeCat(cats.cats.first.id);
      expect(spawner.update(10), isEmpty);
      expect(spawner.totalSpawned, 2);
      expect(spawner.hasReachedTotalLimit, isTrue);
    });
  });

  group('ServiceController and combo', () {
    test('wrong facility keeps selection and emits non-dialog feedback', () {
      final fixture = _serviceFixture();
      String? invalidMessage;
      final services = fixture.createServiceController(
        onInvalidService: (message) => invalidMessage = message,
      );
      fixture.selection.selectCat(fixture.cat);

      final result = services.startService(facilityId: fixture.playFacility.id);

      expect(result, ServiceStartResult.serviceMismatch);
      expect(invalidMessage, 'Bukan layanan ini');
      expect(fixture.selection.isSelected(fixture.cat.id), isTrue);
      expect(fixture.cat.state, CatState.selected);
      fixture.hud.dispose();
    });

    test('service progress pauses and completion includes combo reward', () {
      final fixture = _serviceFixture();
      final startedEvents = <String>[];
      final completedRewards = <int>[];
      final services = fixture.createServiceController(
        onServiceStarted: (catId, facilityId) {
          startedEvents.add('$catId:$facilityId');
        },
        onServiceCompleted: (_, reward) => completedRewards.add(reward),
      );
      fixture.selection.selectCat(fixture.cat);

      expect(
        services.startService(facilityId: fixture.foodFacility.id),
        ServiceStartResult.started,
      );
      services
        ..update(1)
        ..pause()
        ..update(20);

      expect(services.progressForCat(fixture.cat.id), closeTo(1 / 3, 0.01));
      services
        ..resume()
        ..update(2);

      expect(startedEvents, ['cat-1:food']);
      expect(completedRewards, [30]);
      expect(fixture.combo.combo, 1);
      expect(fixture.cat.state, CatState.completed);
      fixture.hud.dispose();
    });

    test(
      'combo bonuses follow the table and reset on timeout or angry cat',
      () {
        final session = GameSessionModel(level: LevelConfig.levelOne);
        final hud = GameHudController(session);
        final combo = ComboController(hudController: hud);

        expect(combo.registerServiceCompleted(), 0);
        expect(combo.registerServiceCompleted(), 2);
        expect(combo.registerServiceCompleted(), 5);
        expect(combo.highestCombo, 3);

        combo.update(8);
        expect(combo.combo, 0);
        expect(hud.combo.value, 0);

        combo
          ..registerServiceCompleted()
          ..registerAngryCat();
        expect(combo.combo, 0);
        expect(combo.highestCombo, 3);
        hud.dispose();
      },
    );
  });

  group('LevelController', () {
    test('calculates zero to three stars at configured thresholds', () {
      final levels = LevelController(LevelConfig.levels);

      expect(levels.calculateStars(earnedCoins: 149, targetCoins: 150), 0);
      expect(levels.calculateStars(earnedCoins: 150, targetCoins: 150), 1);
      expect(levels.calculateStars(earnedCoins: 188, targetCoins: 150), 2);
      expect(levels.calculateStars(earnedCoins: 225, targetCoins: 150), 3);
    });

    test('stores best result and unlocks only the next configured level', () {
      final player = PlayerModel();
      final levels = LevelController(LevelConfig.levels, player: player);

      expect(levels.completeLevel(levelNumber: 1, earnedCoins: 180), 1);
      expect(levels.highestUnlockedLevel, 2);
      expect(levels.highScoreFor(1), 180);
      expect(levels.starsFor(1), 1);

      levels.completeLevel(levelNumber: 1, earnedCoins: 230);
      expect(levels.highScoreFor(1), 230);
      expect(levels.starsFor(1), 3);
      expect(levels.levels, hasLength(10));
    });
  });
}

const _shortLevel = LevelModel(
  number: 99,
  duration: Duration(seconds: 30),
  targetCoins: 50,
  maxCats: 2,
  maxActiveCats: 1,
  spawnInterval: Duration(seconds: 2),
  initialPatience: 100,
  patienceDecreasePerSecond: 3,
  services: [LevelConfig.feeding],
);

_ServiceFixture _serviceFixture() {
  final cats = CatController();
  final cat = CatModel(
    id: 'cat-1',
    name: 'Milo',
    requestedService: ServiceType.feeding,
    variant: 'orange',
  );
  cats.addCat(cat);
  final foodFacility = FacilityModel(
    id: 'food',
    serviceType: ServiceType.feeding,
  );
  final playFacility = FacilityModel(
    id: 'play',
    serviceType: ServiceType.playing,
  );
  final facilities = FacilityController([foodFacility, playFacility]);
  final selection = SelectionController(catController: cats);
  final session = GameSessionModel(level: LevelConfig.levelOne);
  final hud = GameHudController(session);
  final combo = ComboController(hudController: hud);
  return _ServiceFixture(
    cats: cats,
    cat: cat,
    foodFacility: foodFacility,
    playFacility: playFacility,
    facilities: facilities,
    selection: selection,
    hud: hud,
    combo: combo,
  );
}

class _ServiceFixture {
  const _ServiceFixture({
    required this.cats,
    required this.cat,
    required this.foodFacility,
    required this.playFacility,
    required this.facilities,
    required this.selection,
    required this.hud,
    required this.combo,
  });

  final CatController cats;
  final CatModel cat;
  final FacilityModel foodFacility;
  final FacilityModel playFacility;
  final FacilityController facilities;
  final SelectionController selection;
  final GameHudController hud;
  final ComboController combo;

  ServiceController createServiceController({
    void Function(String catId, String facilityId)? onServiceStarted,
    void Function(String catId, int reward)? onServiceCompleted,
    void Function(String message)? onInvalidService,
  }) {
    return ServiceController(
      catController: cats,
      facilityController: facilities,
      selectionController: selection,
      level: LevelConfig.levelOne,
      comboController: combo,
      onServiceStarted: onServiceStarted,
      onServiceCompleted: onServiceCompleted,
      onInvalidService: onInvalidService,
    );
  }
}
