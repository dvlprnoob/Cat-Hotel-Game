import '../enums/cat_personality.dart';
import '../enums/service_type.dart';

class CatPersonalityConfig {
  const CatPersonalityConfig({
    required this.personality,
    required this.patienceMultiplier,
    required this.rewardMultiplier,
    required this.serviceDurationMultiplier,
    this.preferredService,
    this.minimumFacilityLevel = 1,
    this.spawnWeight = 1,
    this.earlyLevelSpawnWeight,
    this.preferredServiceChance = 0,
    this.invalidFacilityPatiencePenalty = 0,
    this.minimumServices = 1,
    this.maximumServices = 1,
    this.chainedServiceChance = 0,
  });

  final CatPersonality personality;

  /// Multiplier untuk laju berkurangnya patience. Nilai di atas 1 lebih cepat.
  final double patienceMultiplier;
  final double rewardMultiplier;
  final double serviceDurationMultiplier;
  final ServiceType? preferredService;
  final int minimumFacilityLevel;
  final int spawnWeight;
  final int? earlyLevelSpawnWeight;
  final double preferredServiceChance;
  final double invalidFacilityPatiencePenalty;
  final int minimumServices;
  final int maximumServices;
  final double chainedServiceChance;

  double rewardMultiplierFor(ServiceType serviceType) {
    if (personality == CatPersonality.playful &&
        serviceType != ServiceType.playing) {
      return 1;
    }
    return rewardMultiplier;
  }

  double durationMultiplierFor(ServiceType serviceType) {
    if (personality == CatPersonality.shy &&
        serviceType != ServiceType.playing) {
      return 1;
    }
    return serviceDurationMultiplier;
  }

  int spawnWeightForLevel(int levelNumber) {
    if (levelNumber <= 3 && earlyLevelSpawnWeight != null) {
      return earlyLevelSpawnWeight!;
    }
    return spawnWeight;
  }
}

class CatPersonalityConfigs {
  const CatPersonalityConfigs._();

  static const normal = CatPersonalityConfig(
    personality: CatPersonality.normal,
    patienceMultiplier: 1,
    rewardMultiplier: 1,
    serviceDurationMultiplier: 1,
    spawnWeight: 34,
    earlyLevelSpawnWeight: 42,
  );

  static const spoiled = CatPersonalityConfig(
    personality: CatPersonality.spoiled,
    patienceMultiplier: 1.25,
    rewardMultiplier: 1.30,
    serviceDurationMultiplier: 1,
    spawnWeight: 14,
    earlyLevelSpawnWeight: 8,
    maximumServices: 2,
    chainedServiceChance: 0.20,
  );

  static const shy = CatPersonalityConfig(
    personality: CatPersonality.shy,
    patienceMultiplier: 1,
    rewardMultiplier: 1.10,
    serviceDurationMultiplier: 1.20,
    preferredService: ServiceType.playing,
    spawnWeight: 13,
    earlyLevelSpawnWeight: 10,
    maximumServices: 2,
    chainedServiceChance: 0.15,
  );

  static const playful = CatPersonalityConfig(
    personality: CatPersonality.playful,
    patienceMultiplier: 1.10,
    rewardMultiplier: 1.25,
    serviceDurationMultiplier: 1,
    preferredService: ServiceType.playing,
    spawnWeight: 15,
    earlyLevelSpawnWeight: 12,
    preferredServiceChance: 0.65,
    maximumServices: 2,
    chainedServiceChance: 0.30,
  );

  static const relaxed = CatPersonalityConfig(
    personality: CatPersonality.relaxed,
    patienceMultiplier: 0.70,
    rewardMultiplier: 0.85,
    serviceDurationMultiplier: 1,
    spawnWeight: 12,
    earlyLevelSpawnWeight: 24,
  );

  static const picky = CatPersonalityConfig(
    personality: CatPersonality.picky,
    patienceMultiplier: 1,
    rewardMultiplier: 1.40,
    serviceDurationMultiplier: 1,
    minimumFacilityLevel: 2,
    invalidFacilityPatiencePenalty: 5,
    spawnWeight: 8,
    earlyLevelSpawnWeight: 4,
    maximumServices: 2,
    chainedServiceChance: 0.25,
  );

  static const vip = CatPersonalityConfig(
    personality: CatPersonality.vip,
    patienceMultiplier: 1.30,
    rewardMultiplier: 1.75,
    serviceDurationMultiplier: 1.10,
    minimumFacilityLevel: 1,
    spawnWeight: 4,
    earlyLevelSpawnWeight: 0,
    minimumServices: 2,
    maximumServices: 3,
    chainedServiceChance: 1,
  );

  static const Map<CatPersonality, CatPersonalityConfig> values = {
    CatPersonality.normal: normal,
    CatPersonality.spoiled: spoiled,
    CatPersonality.shy: shy,
    CatPersonality.playful: playful,
    CatPersonality.relaxed: relaxed,
    CatPersonality.picky: picky,
    CatPersonality.vip: vip,
  };

  static CatPersonalityConfig forPersonality(CatPersonality personality) {
    return values[personality] ?? normal;
  }

  static List<CatPersonality> spawnPoolForLevel(int levelNumber) {
    return [
      for (final config in values.values)
        for (
          var index = 0;
          index < config.spawnWeightForLevel(levelNumber);
          index++
        )
          config.personality,
    ];
  }
}
