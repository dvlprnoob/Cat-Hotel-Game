import 'package:cat_hotel_rush/game/config/cat_personality_config.dart';
import 'package:cat_hotel_rush/game/config/level_config.dart';
import 'package:cat_hotel_rush/game/controllers/cat_controller.dart';
import 'package:cat_hotel_rush/game/controllers/facility_controller.dart';
import 'package:cat_hotel_rush/game/controllers/selection_controller.dart';
import 'package:cat_hotel_rush/game/controllers/service_controller.dart';
import 'package:cat_hotel_rush/game/enums/cat_personality.dart';
import 'package:cat_hotel_rush/game/enums/cat_state.dart';
import 'package:cat_hotel_rush/game/enums/service_type.dart';
import 'package:cat_hotel_rush/game/models/cat_model.dart';
import 'package:cat_hotel_rush/game/models/facility_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Cat personality patience balancing', () {
    test('spoiled loses patience 25 percent faster', () {
      final controller = CatController(patienceDecreasePerSecond: 4);
      final cat = _cat(personality: CatPersonality.spoiled);
      controller
        ..addCat(cat)
        ..updatePatience(2);

      expect(cat.patience, 90);
    });

    test('relaxed loses patience 30 percent slower', () {
      final controller = CatController(patienceDecreasePerSecond: 4);
      final cat = _cat(personality: CatPersonality.relaxed);
      controller
        ..addCat(cat)
        ..updatePatience(2);

      expect(cat.patience, closeTo(94.4, 0.001));
    });
  });

  group('CatModel service queue compatibility', () {
    test('single-service cat remains compatible with requestedService', () {
      final cat = _cat();

      expect(cat.serviceQueue, [ServiceType.feeding]);
      expect(cat.currentRequestedService, ServiceType.feeding);
      expect(cat.requestedService, ServiceType.feeding);
      expect(cat.hasMoreServices, isFalse);
      expect(cat.hasCompletedAllServices, isFalse);
    });

    test('VIP can carry a chained service queue as data', () {
      final cat = CatModel(
        id: 'vip',
        name: 'Mochi',
        variant: 'white',
        personality: CatPersonality.vip,
        serviceQueue: const [
          ServiceType.feeding,
          ServiceType.cleaning,
          ServiceType.playing,
        ],
      );

      expect(cat.currentRequestedService, ServiceType.feeding);
      expect(cat.hasMoreServices, isTrue);

      cat.completeCurrentService();
      expect(cat.currentRequestedService, ServiceType.cleaning);
      cat.moveToNextService();
      expect(cat.currentRequestedService, ServiceType.playing);
      cat.completeCurrentService();
      expect(cat.currentRequestedService, isNull);
      expect(cat.hasCompletedAllServices, isTrue);

      cat.resetServiceProgress();
      expect(cat.currentRequestedService, ServiceType.feeding);
    });
  });

  group('Service personality balancing', () {
    test('picky rejects a facility below its minimum level', () {
      final fixture = _fixture(
        personality: CatPersonality.picky,
        facilityLevel: 1,
      );
      fixture.selection.selectCat(fixture.cat);

      final result = fixture.services.startService(
        facilityId: fixture.facility.id,
      );

      expect(result, ServiceStartResult.facilityLevelTooLow);
      expect(fixture.cat.state, CatState.selected);
      expect(fixture.cat.patience, 95);
      expect(fixture.facility.isAvailable, isTrue);
    });

    test('personality reward multiplier is applied centrally', () {
      final fixture = _fixture(personality: CatPersonality.spoiled);
      ServiceCompletion? completion;
      final services = fixture.createServices(
        onCompleted: (value) => completion = value,
      );
      fixture.selection.selectCat(fixture.cat);

      expect(
        services.startService(facilityId: fixture.facility.id),
        ServiceStartResult.started,
      );
      services.update(3);

      // Base 20 × 1.30 + patience bonus 10.
      expect(completion?.reward, 36);
    });

    test('shy playing service takes 20 percent longer', () {
      final fixture = _fixture(
        personality: CatPersonality.shy,
        serviceType: ServiceType.playing,
        facilityLevel: 1,
      );
      fixture.selection.selectCat(fixture.cat);

      expect(
        fixture.services.startService(facilityId: fixture.facility.id),
        ServiceStartResult.started,
      );

      final active = fixture.services.activeServices[fixture.cat.id];
      expect(active?.duration, closeTo(4.8, 0.001));
    });

    test('all personality numbers come from the central config', () {
      expect(
        CatPersonalityConfigs.forPersonality(
          CatPersonality.playful,
        ).preferredService,
        ServiceType.playing,
      );
      expect(
        CatPersonalityConfigs.forPersonality(
          CatPersonality.vip,
        ).rewardMultiplier,
        1.75,
      );
    });
  });
}

CatModel _cat({
  CatPersonality personality = CatPersonality.normal,
  ServiceType serviceType = ServiceType.feeding,
}) {
  return CatModel(
    id: 'cat-${personality.name}',
    name: 'Test Cat',
    requestedService: serviceType,
    variant: 'orange',
    personality: personality,
  );
}

_PersonalityFixture _fixture({
  required CatPersonality personality,
  ServiceType serviceType = ServiceType.feeding,
  int facilityLevel = 2,
}) {
  final catController = CatController();
  final cat = _cat(personality: personality, serviceType: serviceType);
  catController.addCat(cat);
  final facility = FacilityModel(
    id: 'facility',
    serviceType: serviceType,
    level: facilityLevel,
  );
  final facilityController = FacilityController([facility]);
  final selection = SelectionController(catController: catController);
  return _PersonalityFixture(
    catController: catController,
    cat: cat,
    facility: facility,
    facilityController: facilityController,
    selection: selection,
  );
}

class _PersonalityFixture {
  _PersonalityFixture({
    required this.catController,
    required this.cat,
    required this.facility,
    required this.facilityController,
    required this.selection,
  }) : services = ServiceController(
         catController: catController,
         facilityController: facilityController,
         selectionController: selection,
         level: LevelConfig.levelOne,
       );

  final CatController catController;
  final CatModel cat;
  final FacilityModel facility;
  final FacilityController facilityController;
  final SelectionController selection;
  final ServiceController services;

  ServiceController createServices({
    void Function(ServiceCompletion completion)? onCompleted,
  }) {
    return ServiceController(
      catController: catController,
      facilityController: facilityController,
      selectionController: selection,
      level: LevelConfig.levelOne,
      onCompleted: onCompleted,
    );
  }
}
