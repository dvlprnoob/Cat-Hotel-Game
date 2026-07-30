import '../enums/service_type.dart';
import '../models/level_model.dart';
import '../models/service_model.dart';

class LevelConfig {
  const LevelConfig._();

  static const feeding = ServiceModel(
    type: ServiceType.feeding,
    duration: Duration(seconds: 3),
    baseReward: 20,
  );

  static const cleaning = ServiceModel(
    type: ServiceType.cleaning,
    duration: Duration(seconds: 5),
    baseReward: 30,
  );

  static const playing = ServiceModel(
    type: ServiceType.playing,
    duration: Duration(seconds: 4),
    baseReward: 25,
  );

  static const levelOne = LevelModel(
    number: 1,
    duration: Duration(seconds: 90),
    targetCoins: 150,
    maxCats: 8,
    spawnInterval: Duration(seconds: 8),
    initialPatience: 100,
    patienceDecreasePerSecond: 3,
    services: [feeding, cleaning, playing],
  );

  static const levelTwo = LevelModel(
    number: 2,
    duration: Duration(seconds: 90),
    targetCoins: 190,
    maxCats: 9,
    spawnInterval: Duration(milliseconds: 7500),
    initialPatience: 100,
    patienceDecreasePerSecond: 3,
    services: [feeding, cleaning],
  );

  static const levelThree = LevelModel(
    number: 3,
    duration: Duration(seconds: 100),
    targetCoins: 240,
    maxCats: 11,
    spawnInterval: Duration(seconds: 7),
    initialPatience: 100,
    patienceDecreasePerSecond: 3.2,
    services: [feeding, cleaning, playing],
  );

  static const levelFour = LevelModel(
    number: 4,
    duration: Duration(seconds: 100),
    targetCoins: 290,
    maxCats: 12,
    spawnInterval: Duration(milliseconds: 6800),
    initialPatience: 100,
    patienceDecreasePerSecond: 3.3,
    services: [feeding, playing],
  );

  static const levelFive = LevelModel(
    number: 5,
    duration: Duration(seconds: 110),
    targetCoins: 350,
    maxCats: 14,
    spawnInterval: Duration(milliseconds: 6500),
    initialPatience: 100,
    patienceDecreasePerSecond: 3.4,
    services: [feeding, cleaning, playing],
    facilityCounts: {
      ServiceType.feeding: 2,
      ServiceType.cleaning: 1,
      ServiceType.playing: 1,
    },
  );

  static const levelSix = LevelModel(
    number: 6,
    duration: Duration(seconds: 110),
    targetCoins: 410,
    maxCats: 15,
    spawnInterval: Duration(milliseconds: 6200),
    initialPatience: 100,
    patienceDecreasePerSecond: 3.5,
    services: [cleaning, playing],
  );

  static const levelSeven = LevelModel(
    number: 7,
    duration: Duration(seconds: 120),
    targetCoins: 480,
    maxCats: 17,
    spawnInterval: Duration(seconds: 6),
    initialPatience: 100,
    patienceDecreasePerSecond: 3.6,
    services: [feeding, cleaning, playing],
    facilityCounts: {
      ServiceType.feeding: 1,
      ServiceType.cleaning: 2,
      ServiceType.playing: 1,
    },
  );

  static const levelEight = LevelModel(
    number: 8,
    duration: Duration(seconds: 120),
    targetCoins: 550,
    maxCats: 18,
    spawnInterval: Duration(milliseconds: 5700),
    initialPatience: 100,
    patienceDecreasePerSecond: 3.8,
    services: [feeding, cleaning, playing],
  );

  static const levelNine = LevelModel(
    number: 9,
    duration: Duration(seconds: 130),
    targetCoins: 630,
    maxCats: 20,
    spawnInterval: Duration(milliseconds: 5400),
    initialPatience: 100,
    patienceDecreasePerSecond: 4,
    services: [feeding, playing],
    facilityCounts: {
      ServiceType.feeding: 2,
      ServiceType.cleaning: 1,
      ServiceType.playing: 2,
    },
  );

  static const levelTen = LevelModel(
    number: 10,
    duration: Duration(seconds: 130),
    targetCoins: 720,
    maxCats: 22,
    spawnInterval: Duration(seconds: 5),
    initialPatience: 100,
    patienceDecreasePerSecond: 4.2,
    services: [feeding, cleaning, playing],
    facilityCounts: {
      ServiceType.feeding: 2,
      ServiceType.cleaning: 2,
      ServiceType.playing: 2,
    },
  );

  static const levels = [
    levelOne,
    levelTwo,
    levelThree,
    levelFour,
    levelFive,
    levelSix,
    levelSeven,
    levelEight,
    levelNine,
    levelTen,
  ];
}
