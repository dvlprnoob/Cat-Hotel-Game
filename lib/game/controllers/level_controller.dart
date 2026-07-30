import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../enums/service_type.dart';
import '../models/level_model.dart';
import '../models/player_model.dart';
import '../services/storage_service.dart';

class LevelController {
  LevelController(
    Iterable<LevelModel> levels, {
    PlayerModel? player,
    StorageService? storageService,
  }) : _levels = List.of(levels)..sort((a, b) => a.number.compareTo(b.number)),
       player = player ?? PlayerModel(),
       _storageService = storageService;

  static const int levelTwoUpgradeCost = 300;
  static const int levelThreeUpgradeCost = 700;

  final List<LevelModel> _levels;
  final PlayerModel player;
  final StorageService? _storageService;
  final ValueNotifier<int> revision = ValueNotifier(0);
  bool _isLoaded = false;

  UnmodifiableListView<LevelModel> get levels => UnmodifiableListView(_levels);

  int get highestUnlockedLevel => player.highestUnlockedLevel;
  bool get isLoaded => _isLoaded;

  Future<void> loadProgress() async {
    if (_isLoaded) {
      return;
    }
    final storedPlayer = await _storageService?.loadPlayer();
    if (storedPlayer != null) {
      player.copyFrom(storedPlayer);
    }
    _isLoaded = true;
    _notifyChanged();
  }

  LevelModel? findLevel(int number) {
    for (final level in _levels) {
      if (level.number == number) {
        return level;
      }
    }
    return null;
  }

  LevelModel? nextLevel(int currentLevel) {
    return findLevel(currentLevel + 1);
  }

  bool isUnlocked(int levelNumber) {
    return levelNumber <= player.highestUnlockedLevel;
  }

  int highScoreFor(int levelNumber) {
    return player.highScores[levelNumber] ?? 0;
  }

  int starsFor(int levelNumber) {
    return player.stars[levelNumber] ?? 0;
  }

  int facilityLevel(ServiceType type) {
    return player.facilityLevels[type] ?? 1;
  }

  int? upgradeCost(ServiceType type) {
    return switch (facilityLevel(type)) {
      1 => levelTwoUpgradeCost,
      2 => levelThreeUpgradeCost,
      _ => null,
    };
  }

  bool canUpgradeFacility(ServiceType type) {
    final cost = upgradeCost(type);
    return cost != null && player.totalCoins >= cost;
  }

  bool upgradeFacility(ServiceType type) {
    final cost = upgradeCost(type);
    if (cost == null || !player.spendCoins(cost)) {
      return false;
    }
    player.facilityLevels[type] = facilityLevel(type) + 1;
    _saveAndNotify();
    return true;
  }

  int calculateStars({required int earnedCoins, required int targetCoins}) {
    if (targetCoins <= 0 || earnedCoins < targetCoins) {
      return 0;
    }
    if (earnedCoins >= (targetCoins * 1.5).ceil()) {
      return 3;
    }
    if (earnedCoins >= (targetCoins * 1.25).ceil()) {
      return 2;
    }
    return 1;
  }

  int completeLevel({
    required int levelNumber,
    required int earnedCoins,
    int servedCats = 0,
  }) {
    final level = findLevel(levelNumber);
    if (level == null || earnedCoins < 0 || servedCats < 0) {
      return 0;
    }

    final stars = calculateStars(
      earnedCoins: earnedCoins,
      targetCoins: level.targetCoins,
    );
    player
      ..addCoins(earnedCoins)
      ..recordHighScore(level: levelNumber, score: earnedCoins)
      ..recordStars(level: levelNumber, count: stars)
      ..levelsPlayed += 1
      ..totalCatsServed += servedCats;

    if (stars > 0 && nextLevel(levelNumber) != null) {
      player.unlockLevel(levelNumber + 1);
    }
    _saveAndNotify();
    return stars;
  }

  void updateSettings({
    bool? musicEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) {
    if (musicEnabled != null) {
      player.isMusicEnabled = musicEnabled;
    }
    if (soundEnabled != null) {
      player.isSoundEffectEnabled = soundEnabled;
    }
    if (vibrationEnabled != null) {
      player.isVibrationEnabled = vibrationEnabled;
    }
    _saveAndNotify();
  }

  Future<bool> persistProgress() async {
    return await _storageService?.savePlayer(player) ?? true;
  }

  void dispose() {
    revision.dispose();
  }

  void _saveAndNotify() {
    _notifyChanged();
    unawaited(persistProgress());
  }

  void _notifyChanged() {
    revision.value += 1;
  }
}
