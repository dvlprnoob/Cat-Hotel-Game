import 'package:cat_hotel_rush/game/config/level_config.dart';
import 'package:cat_hotel_rush/game/controllers/level_controller.dart';
import 'package:cat_hotel_rush/game/enums/service_type.dart';
import 'package:cat_hotel_rush/game/models/player_model.dart';
import 'package:cat_hotel_rush/game/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('StorageService saves and restores all player progression', () async {
    final storage = StorageService();
    final player = PlayerModel(
      totalCoins: 975,
      highestUnlockedLevel: 4,
      highScores: {1: 240, 2: 310},
      stars: {1: 3, 2: 2},
      facilityLevels: {ServiceType.feeding: 3, ServiceType.cleaning: 2},
      isMusicEnabled: false,
      isSoundEffectEnabled: false,
      isVibrationEnabled: false,
      levelsPlayed: 8,
      totalCatsServed: 51,
    );

    expect(await storage.savePlayer(player), isTrue);
    final restored = await storage.loadPlayer();

    expect(restored.totalCoins, 975);
    expect(restored.highestUnlockedLevel, 4);
    expect(restored.highScores, {1: 240, 2: 310});
    expect(restored.stars, {1: 3, 2: 2});
    expect(restored.facilityLevels[ServiceType.feeding], 3);
    expect(restored.facilityLevels[ServiceType.cleaning], 2);
    expect(restored.facilityLevels[ServiceType.playing], 1);
    expect(restored.isMusicEnabled, isFalse);
    expect(restored.isSoundEffectEnabled, isFalse);
    expect(restored.isVibrationEnabled, isFalse);
    expect(restored.levelsPlayed, 8);
    expect(restored.totalCatsServed, 51);
  });

  test(
    'facility upgrades charge coins, stop at level three, and persist',
    () async {
      final storage = StorageService();
      final controller = LevelController(
        LevelConfig.levels,
        player: PlayerModel(totalCoins: 1000),
        storageService: storage,
      );

      expect(controller.upgradeFacility(ServiceType.feeding), isTrue);
      expect(controller.facilityLevel(ServiceType.feeding), 2);
      expect(controller.player.totalCoins, 700);
      expect(controller.upgradeFacility(ServiceType.feeding), isTrue);
      expect(controller.facilityLevel(ServiceType.feeding), 3);
      expect(controller.player.totalCoins, 0);
      expect(controller.upgradeFacility(ServiceType.feeding), isFalse);
      await controller.persistProgress();

      final restoredController = LevelController(
        LevelConfig.levels,
        storageService: storage,
      );
      await restoredController.loadProgress();

      expect(restoredController.facilityLevel(ServiceType.feeding), 3);
      expect(restoredController.player.totalCoins, 0);

      controller.dispose();
      restoredController.dispose();
    },
  );

  test(
    'completed levels persist rewards, scores, stars, and statistics',
    () async {
      final storage = StorageService();
      final controller = LevelController(
        LevelConfig.levels,
        storageService: storage,
      );

      expect(
        controller.completeLevel(
          levelNumber: 1,
          earnedCoins: 230,
          servedCats: 7,
        ),
        3,
      );
      await controller.persistProgress();

      final restored = await storage.loadPlayer();
      expect(restored.totalCoins, 230);
      expect(restored.highestUnlockedLevel, 2);
      expect(restored.highScores[1], 230);
      expect(restored.stars[1], 3);
      expect(restored.levelsPlayed, 1);
      expect(restored.totalCatsServed, 7);

      controller.dispose();
    },
  );
}
