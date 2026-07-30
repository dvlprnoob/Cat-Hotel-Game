import 'dart:math';

import '../config/cat_personality_config.dart';
import '../enums/cat_personality.dart';
import '../enums/service_type.dart';
import '../models/cat_model.dart';
import '../models/level_model.dart';
import '../models/service_model.dart';
import 'cat_controller.dart';

class SpawnController {
  SpawnController({
    required CatController catController,
    required LevelModel level,
    Random? random,
    this.onCatSpawned,
  }) : _catController = catController,
       _level = level,
       _random = random ?? Random();

  static const _names = ['Milo', 'Luna', 'Mochi', 'Leo', 'Nala', 'Coco'];
  static const _variants = ['white', 'orange', 'grey'];
  static const double _firstSpawnDelay = 1;
  static const double _queueRetryDelay = 0.5;

  final CatController _catController;
  final LevelModel _level;
  final Random _random;
  final void Function(CatModel cat)? onCatSpawned;

  int _spawnedCount = 0;
  bool _isRunning = false;
  bool _isPaused = false;
  double _secondsUntilNextSpawn = _firstSpawnDelay;

  int get totalSpawned => _spawnedCount;
  bool get isPaused => _isPaused;
  bool get hasReachedTotalLimit => _spawnedCount >= _level.maxCats;

  CatModel? start() {
    if (_isRunning) {
      return null;
    }
    _isRunning = true;
    _isPaused = false;
    _secondsUntilNextSpawn = _firstSpawnDelay;
    return null;
  }

  List<CatModel> update(double deltaSeconds) {
    if (!_isRunning || _isPaused || deltaSeconds <= 0 || hasReachedTotalLimit) {
      return const [];
    }

    _secondsUntilNextSpawn -= deltaSeconds;
    if (_secondsUntilNextSpawn > 0.000001) {
      return const [];
    }

    final cat = _spawnCat();
    if (cat == null) {
      _secondsUntilNextSpawn = _queueRetryDelay;
      return const [];
    }

    _secondsUntilNextSpawn = _nextInterval();
    return [cat];
  }

  void pause() {
    if (_isRunning) {
      _isPaused = true;
    }
  }

  void resume() {
    if (_isRunning) {
      _isPaused = false;
    }
  }

  void stop() {
    _isRunning = false;
    _isPaused = false;
  }

  void reset() {
    _spawnedCount = 0;
    _isRunning = false;
    _isPaused = false;
    _secondsUntilNextSpawn = _firstSpawnDelay;
  }

  CatModel? _spawnCat() {
    if (hasReachedTotalLimit ||
        _catController.activeCatCount >= _level.maxActiveCats) {
      return null;
    }

    final personality = _selectPersonality();
    final personalityConfig = CatPersonalityConfigs.forPersonality(personality);
    final service = _selectService(personalityConfig);
    final serviceQueue = _createServiceQueue(
      firstService: service,
      personality: personalityConfig,
    );
    _spawnedCount += 1;

    final cat = CatModel(
      id: 'level-${_level.number}-cat-$_spawnedCount',
      name: _names[_random.nextInt(_names.length)],
      requestedService: service.type,
      serviceQueue: serviceQueue,
      variant: _variants[_random.nextInt(_variants.length)],
      patience: _level.initialPatience,
      reward: service.baseReward,
      personality: personality,
    );
    _catController.addCat(cat);
    onCatSpawned?.call(cat);
    return cat;
  }

  double _nextInterval() {
    final baseSeconds =
        _level.spawnInterval.inMicroseconds / Duration.microsecondsPerSecond;
    final variation = 0.9 + (_random.nextDouble() * 0.2);
    return baseSeconds * variation;
  }

  CatPersonality _selectPersonality() {
    final pool = CatPersonalityConfigs.spawnPoolForLevel(_level.number);
    return pool[_random.nextInt(pool.length)];
  }

  ServiceModel _selectService(CatPersonalityConfig personality) {
    final preferredService = personality.preferredService;
    if (preferredService != null &&
        personality.preferredServiceChance > 0 &&
        _random.nextDouble() < personality.preferredServiceChance) {
      final preferred = _serviceForType(preferredService);
      if (preferred != null) {
        return preferred;
      }
    }
    return _level.services[_random.nextInt(_level.services.length)];
  }

  ServiceModel? _serviceForType(ServiceType type) {
    for (final service in _level.services) {
      if (service.type == type) {
        return service;
      }
    }
    return null;
  }

  List<ServiceType> _createServiceQueue({
    required ServiceModel firstService,
    required CatPersonalityConfig personality,
  }) {
    var serviceCount = personality.minimumServices;
    final additionalRange =
        personality.maximumServices - personality.minimumServices;
    if (additionalRange > 0) {
      if (personality.minimumServices > 1) {
        serviceCount += _random.nextInt(additionalRange + 1);
      } else if (_random.nextDouble() < personality.chainedServiceChance) {
        serviceCount += 1 + _random.nextInt(additionalRange);
      }
    }

    final queue = <ServiceType>[firstService.type];
    while (queue.length < serviceCount) {
      final candidates = _level.services
          .where((service) => service.type != queue.last)
          .toList(growable: false);
      final pool = candidates.isEmpty ? _level.services : candidates;
      queue.add(pool[_random.nextInt(pool.length)].type);
    }
    return queue;
  }
}
