import '../enums/service_type.dart';

class PlayerModel {
  PlayerModel({
    this.totalCoins = 0,
    this.highestUnlockedLevel = 1,
    Map<int, int>? highScores,
    Map<int, int>? stars,
    Map<ServiceType, int>? facilityLevels,
    this.isMusicEnabled = true,
    this.isSoundEffectEnabled = true,
    this.isVibrationEnabled = true,
    this.levelsPlayed = 0,
    this.totalCatsServed = 0,
  }) : highScores = Map<int, int>.from(highScores ?? const {}),
       stars = Map<int, int>.from(stars ?? const {}),
       facilityLevels = {
         for (final type in ServiceType.values)
           type: facilityLevels?[type]?.clamp(1, 3) ?? 1,
       };

  int totalCoins;
  int highestUnlockedLevel;
  final Map<int, int> highScores;
  final Map<int, int> stars;
  final Map<ServiceType, int> facilityLevels;
  bool isMusicEnabled;
  bool isSoundEffectEnabled;
  bool isVibrationEnabled;
  int levelsPlayed;
  int totalCatsServed;

  void addCoins(int amount) {
    if (amount > 0) {
      totalCoins += amount;
    }
  }

  bool spendCoins(int amount) {
    if (amount <= 0 || totalCoins < amount) {
      return false;
    }
    totalCoins -= amount;
    return true;
  }

  void unlockLevel(int level) {
    if (level > highestUnlockedLevel) {
      highestUnlockedLevel = level;
    }
  }

  void recordHighScore({required int level, required int score}) {
    if (level < 1 || score < 0) {
      return;
    }

    final currentScore = highScores[level] ?? 0;
    if (score > currentScore) {
      highScores[level] = score;
    }
  }

  void recordStars({required int level, required int count}) {
    if (level < 1 || count < 0) {
      return;
    }
    final currentStars = stars[level] ?? 0;
    if (count > currentStars) {
      stars[level] = count.clamp(0, 3);
    }
  }

  void copyFrom(PlayerModel other) {
    totalCoins = other.totalCoins;
    highestUnlockedLevel = other.highestUnlockedLevel;
    highScores
      ..clear()
      ..addAll(other.highScores);
    stars
      ..clear()
      ..addAll(other.stars);
    facilityLevels
      ..clear()
      ..addAll(other.facilityLevels);
    isMusicEnabled = other.isMusicEnabled;
    isSoundEffectEnabled = other.isSoundEffectEnabled;
    isVibrationEnabled = other.isVibrationEnabled;
    levelsPlayed = other.levelsPlayed;
    totalCatsServed = other.totalCatsServed;
  }
}
