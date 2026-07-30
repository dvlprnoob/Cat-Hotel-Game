import 'dart:math';

import 'package:cat_hotel_rush/game/config/level_config.dart';
import 'package:cat_hotel_rush/game/controllers/cat_controller.dart';
import 'package:cat_hotel_rush/game/controllers/facility_controller.dart';
import 'package:cat_hotel_rush/game/controllers/game_controller.dart';
import 'package:cat_hotel_rush/game/controllers/game_hud_controller.dart';
import 'package:cat_hotel_rush/game/controllers/selection_controller.dart';
import 'package:cat_hotel_rush/game/controllers/service_controller.dart';
import 'package:cat_hotel_rush/game/controllers/spawn_controller.dart';
import 'package:cat_hotel_rush/game/enums/cat_state.dart';
import 'package:cat_hotel_rush/game/enums/game_status.dart';
import 'package:cat_hotel_rush/game/enums/service_type.dart';
import 'package:cat_hotel_rush/game/models/cat_model.dart';
import 'package:cat_hotel_rush/game/models/facility_model.dart';
import 'package:cat_hotel_rush/game/models/game_session_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('GameController updates timer, patience, reward, and HUD', () {
    final cats = CatController();
    final cat = CatModel(
      id: 'cat-1',
      name: 'Milo',
      requestedService: ServiceType.feeding,
      variant: 'orange',
      patience: 3,
    );
    cats.addCat(cat);
    final session = GameSessionModel(level: LevelConfig.levelOne);
    final hud = GameHudController(session);
    final game = GameController(
      session: session,
      catController: cats,
      hudController: hud,
    );

    game.startGame();
    game.update(1);

    expect(session.remainingTime, const Duration(seconds: 89));
    expect(cat.state, CatState.angry);
    expect(hud.angryCats.value, 1);

    game.addReward(30);
    expect(session.earnedCoins, 30);
    expect(hud.earnedCoins.value, 30);
    hud.dispose();
  });

  test('SelectionController keeps only one selectable cat selected', () {
    final cats = CatController();
    final first = _cat('first', ServiceType.feeding);
    final second = _cat('second', ServiceType.playing);
    cats
      ..addCat(first)
      ..addCat(second);
    final selection = SelectionController(catController: cats);

    expect(selection.selectCat(first), isTrue);
    expect(selection.selectCat(second), isTrue);

    expect(first.state, CatState.waiting);
    expect(second.state, CatState.selected);
    expect(selection.selectedCatId, second.id);
  });

  test('ServiceController validates, progresses, and rewards service', () {
    final cats = CatController();
    final cat = _cat('cat-1', ServiceType.feeding);
    cats.addCat(cat);
    final facility = FacilityModel(
      id: 'food',
      serviceType: ServiceType.feeding,
    );
    final facilities = FacilityController([facility]);
    final selection = SelectionController(catController: cats);
    ServiceCompletion? completion;
    final services = ServiceController(
      catController: cats,
      facilityController: facilities,
      selectionController: selection,
      level: LevelConfig.levelOne,
      onCompleted: (value) => completion = value,
    );

    selection.selectCat(cat);
    expect(
      services.startService(facilityId: facility.id),
      ServiceStartResult.started,
    );
    expect(cat.state, CatState.beingServed);
    expect(facility.isAvailable, isFalse);

    services.update(3);

    expect(cat.state, CatState.completed);
    expect(facility.isAvailable, isTrue);
    expect(completion?.reward, 30);
  });

  test('SpawnController waits for the initial spawn delay', () {
    final cats = CatController();
    final spawner = SpawnController(
      catController: cats,
      level: LevelConfig.levelOne,
      random: Random(1),
    );

    expect(spawner.start(), isNull);
    expect(cats.cats, isEmpty);
    expect(spawner.update(0.9), isEmpty);
    expect(spawner.update(0.1), hasLength(1));
  });

  test('GameController resolves status when time runs out', () {
    final cats = CatController();
    final session = GameSessionModel(
      level: LevelConfig.levelOne,
      remainingTime: const Duration(seconds: 1),
      earnedCoins: 200,
    );
    final hud = GameHudController(session);
    final game = GameController(
      session: session,
      catController: cats,
      hudController: hud,
    );

    game.startGame();
    game.update(1);

    expect(session.status, GameStatus.completed);
    hud.dispose();
  });
}

CatModel _cat(String id, ServiceType serviceType) {
  return CatModel(
    id: id,
    name: 'Test Cat',
    requestedService: serviceType,
    variant: 'grey',
  );
}
