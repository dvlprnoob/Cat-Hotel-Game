import 'dart:math';

import 'package:cat_hotel_rush/game/config/level_config.dart';
import 'package:cat_hotel_rush/game/controllers/cat_controller.dart';
import 'package:cat_hotel_rush/game/controllers/combo_controller.dart';
import 'package:cat_hotel_rush/game/controllers/facility_controller.dart';
import 'package:cat_hotel_rush/game/controllers/game_hud_controller.dart';
import 'package:cat_hotel_rush/game/controllers/selection_controller.dart';
import 'package:cat_hotel_rush/game/controllers/service_controller.dart';
import 'package:cat_hotel_rush/game/controllers/spawn_controller.dart';
import 'package:cat_hotel_rush/game/enums/cat_personality.dart';
import 'package:cat_hotel_rush/game/enums/cat_state.dart';
import 'package:cat_hotel_rush/game/enums/service_type.dart';
import 'package:cat_hotel_rush/game/models/cat_model.dart';
import 'package:cat_hotel_rush/game/models/facility_model.dart';
import 'package:cat_hotel_rush/game/models/game_session_model.dart';
import 'package:cat_hotel_rush/game/views/components/request_bubble_component.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('single-service cat completes immediately', () {
    final fixture = _ChainFixture([ServiceType.feeding]);
    final completions = <ServiceCompletion>[];
    final services = fixture.createServices(completions.add);

    fixture.selection.selectCat(fixture.cat);
    expect(
      services.startService(facilityId: fixture.feeding.id),
      ServiceStartResult.started,
    );
    services.update(3);

    expect(fixture.cat.state, CatState.completed);
    expect(fixture.cat.hasCompletedAllServices, isTrue);
    expect(completions.single.isCatFullyServed, isTrue);
    expect(fixture.combo.combo, 1);
    fixture.dispose();
  });

  test('two-service cat returns to queue with its second request', () {
    final fixture = _ChainFixture([ServiceType.feeding, ServiceType.cleaning]);
    final completions = <ServiceCompletion>[];
    final services = fixture.createServices(completions.add);

    fixture.selection.selectCat(fixture.cat);
    services
      ..startService(facilityId: fixture.feeding.id)
      ..update(3);

    expect(fixture.cat.state, CatState.waiting);
    expect(fixture.cat.currentRequestedService, ServiceType.cleaning);
    expect(fixture.cat.hasMoreServices, isFalse);
    expect(completions.single.isCatFullyServed, isFalse);
    expect(fixture.cats.getCatsReadyToLeave(), isNot(contains(fixture.cat)));
    fixture.dispose();
  });

  test('served and combo only advance after the whole chain', () {
    final fixture = _ChainFixture([ServiceType.feeding, ServiceType.cleaning]);
    var servedCats = 0;
    final completions = <ServiceCompletion>[];
    final services = fixture.createServices((completion) {
      completions.add(completion);
      if (completion.isCatFullyServed) {
        servedCats += 1;
      }
    });

    fixture.selection.selectCat(fixture.cat);
    services
      ..startService(facilityId: fixture.feeding.id)
      ..update(3);

    expect(servedCats, 0);
    expect(fixture.combo.combo, 0);

    fixture.selection.selectCat(fixture.cat);
    services
      ..startService(facilityId: fixture.cleaning.id)
      ..update(5);

    expect(servedCats, 1);
    expect(fixture.combo.combo, 1);
    expect(fixture.cat.state, CatState.completed);
    expect(completions.last.chainBonus, 10);
    // Cleaning 30 + patience 10 + chain completion 10.
    expect(completions.last.reward, 50);
    fixture.dispose();
  });

  test('three-service chain awards twenty completion coins', () {
    final fixture = _ChainFixture([
      ServiceType.feeding,
      ServiceType.cleaning,
      ServiceType.playing,
    ]);
    final completions = <ServiceCompletion>[];
    final services = fixture.createServices(completions.add);

    _complete(
      fixture: fixture,
      services: services,
      facility: fixture.feeding,
      seconds: 3,
    );
    _complete(
      fixture: fixture,
      services: services,
      facility: fixture.cleaning,
      seconds: 5,
    );
    _complete(
      fixture: fixture,
      services: services,
      facility: fixture.playing,
      seconds: 4,
    );

    expect(completions.map((value) => value.chainBonus), [0, 0, 20]);
    expect(completions.last.isCatFullyServed, isTrue);
    fixture.dispose();
  });

  test('request bubble reads the currently active service', () {
    final cat = CatModel(
      id: 'bubble-cat',
      name: 'Mochi',
      variant: 'white',
      serviceQueue: const [ServiceType.feeding, ServiceType.playing],
    );
    final bubble = RequestBubbleComponent(
      serviceTypeProvider: () => cat.currentRequestedService,
    );

    expect(bubble.displayedServiceType, ServiceType.feeding);
    cat.completeCurrentService();
    expect(bubble.displayedServiceType, ServiceType.playing);
  });

  test('VIP spawned after early levels receives two or three services', () {
    final cats = CatController();
    final spawner = SpawnController(
      catController: cats,
      level: LevelConfig.levelFour,
      random: _AlwaysLastRandom(),
    );

    spawner.start();
    final cat = spawner.update(1).single;

    expect(cat.personality, CatPersonality.vip);
    expect(cat.serviceQueue.length, inInclusiveRange(2, 3));
  });
}

class _AlwaysLastRandom implements Random {
  @override
  bool nextBool() => true;

  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => max - 1;
}

void _complete({
  required _ChainFixture fixture,
  required ServiceController services,
  required FacilityModel facility,
  required double seconds,
}) {
  fixture.selection.selectCat(fixture.cat);
  expect(
    services.startService(facilityId: facility.id),
    ServiceStartResult.started,
  );
  services.update(seconds);
}

class _ChainFixture {
  _ChainFixture(List<ServiceType> queue)
    : cat = CatModel(
        id: 'chain-cat',
        name: 'Mochi',
        variant: 'white',
        personality: CatPersonality.normal,
        serviceQueue: queue,
      ),
      feeding = FacilityModel(id: 'feeding', serviceType: ServiceType.feeding),
      cleaning = FacilityModel(
        id: 'cleaning',
        serviceType: ServiceType.cleaning,
      ),
      playing = FacilityModel(id: 'playing', serviceType: ServiceType.playing) {
    cats.addCat(cat);
    facilities = FacilityController([feeding, cleaning, playing]);
    selection = SelectionController(catController: cats);
    hud = GameHudController(GameSessionModel(level: LevelConfig.levelOne));
    combo = ComboController(hudController: hud);
  }

  final CatController cats = CatController();
  final CatModel cat;
  final FacilityModel feeding;
  final FacilityModel cleaning;
  final FacilityModel playing;
  late final FacilityController facilities;
  late final SelectionController selection;
  late final GameHudController hud;
  late final ComboController combo;

  ServiceController createServices(
    void Function(ServiceCompletion completion) onCompleted,
  ) {
    return ServiceController(
      catController: cats,
      facilityController: facilities,
      selectionController: selection,
      level: LevelConfig.levelOne,
      comboController: combo,
      onCompleted: onCompleted,
    );
  }

  void dispose() {
    hud.dispose();
  }
}
