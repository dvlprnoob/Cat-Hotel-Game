import 'dart:collection';

import '../config/cat_personality_config.dart';
import '../config/game_config.dart';
import '../enums/cat_state.dart';
import '../enums/service_type.dart';
import '../models/cat_model.dart';
import '../models/facility_model.dart';
import '../models/level_model.dart';
import 'cat_controller.dart';
import 'combo_controller.dart';
import 'facility_controller.dart';
import 'selection_controller.dart';

enum ServiceStartResult {
  started,
  noCatSelected,
  catUnavailable,
  facilityUnavailable,
  serviceMismatch,
  facilityLevelTooLow,
}

class ActiveService {
  ActiveService({
    required this.catId,
    required this.facilityId,
    required this.duration,
  });

  final String catId;
  final String facilityId;
  final double duration;
  double elapsed = 0;

  double get progress {
    if (duration <= 0) {
      return 1;
    }
    return (elapsed / duration).clamp(0, 1);
  }

  bool get isCompleted => elapsed >= duration;
}

class ServiceCompletion {
  const ServiceCompletion({
    required this.cat,
    required this.facility,
    required this.reward,
    required this.completedService,
    required this.isCatFullyServed,
    this.comboBonus = 0,
    this.chainBonus = 0,
  });

  final CatModel cat;
  final FacilityModel facility;
  final int reward;
  final ServiceType completedService;
  final bool isCatFullyServed;
  final int comboBonus;
  final int chainBonus;
}

class ServiceController {
  ServiceController({
    required CatController catController,
    required FacilityController facilityController,
    required SelectionController selectionController,
    required LevelModel level,
    ComboController? comboController,
    void Function(ServiceCompletion completion)? onCompleted,
    this.onServiceStarted,
    this.onServiceCompleted,
    this.onInvalidService,
    this.canProcessServices,
  }) : _catController = catController,
       _facilityController = facilityController,
       _selectionController = selectionController,
       _level = level,
       _comboController = comboController,
       _onCompleted = onCompleted;

  final CatController _catController;
  final FacilityController _facilityController;
  final SelectionController _selectionController;
  final LevelModel _level;
  final ComboController? _comboController;
  final void Function(ServiceCompletion completion)? _onCompleted;
  final void Function(String catId, String facilityId)? onServiceStarted;
  final void Function(String catId, int reward)? onServiceCompleted;
  final void Function(String message)? onInvalidService;
  final bool Function()? canProcessServices;
  final Map<String, ActiveService> _activeServices = {};
  bool _isPaused = false;

  UnmodifiableMapView<String, ActiveService> get activeServices =>
      UnmodifiableMapView(_activeServices);

  bool get isPaused => _isPaused;

  ServiceStartResult startService({required String facilityId}) {
    final cat = _selectionController.selectedCat;
    if (cat == null) {
      return _invalid(
        ServiceStartResult.noCatSelected,
        'Pilih kucing terlebih dahulu',
      );
    }
    if (!cat.canBeServed) {
      return _invalid(
        ServiceStartResult.catUnavailable,
        'Kucing tidak dapat dilayani',
      );
    }

    final facility = _facilityController.findById(facilityId);
    if (facility == null || !facility.isAvailable) {
      return _invalid(
        ServiceStartResult.facilityUnavailable,
        'Sedang digunakan',
      );
    }
    if (facility.serviceType != cat.requestedService) {
      return _invalid(ServiceStartResult.serviceMismatch, 'Bukan layanan ini');
    }
    final personality = CatPersonalityConfigs.forPersonality(cat.personality);
    if (facility.level < personality.minimumFacilityLevel) {
      cat.reducePatience(personality.invalidFacilityPatiencePenalty);
      return _invalid(
        ServiceStartResult.facilityLevelTooLow,
        'Fasilitas perlu di-upgrade',
      );
    }

    final service = _level.serviceForType(cat.requestedService);
    if (service == null ||
        !_facilityController.assignCat(
          facilityId: facility.id,
          catId: cat.id,
        )) {
      return _invalid(
        ServiceStartResult.facilityUnavailable,
        'Fasilitas tidak tersedia',
      );
    }
    if (!cat.startService()) {
      _facilityController.releaseFacility(facility.id);
      return _invalid(
        ServiceStartResult.catUnavailable,
        'Kucing tidak dapat dilayani',
      );
    }

    final facilityDuration = _facilityController.serviceDuration(
      facilityId: facility.id,
      service: service,
    );
    final durationMultiplier = personality.durationMultiplierFor(service.type);
    final duration = Duration(
      microseconds: (facilityDuration.inMicroseconds * durationMultiplier)
          .round(),
    );
    _activeServices[cat.id] = ActiveService(
      catId: cat.id,
      facilityId: facility.id,
      duration: duration.inMicroseconds / Duration.microsecondsPerSecond,
    );
    _selectionController.forgetSelection();
    onServiceStarted?.call(cat.id, facility.id);
    return ServiceStartResult.started;
  }

  void update(double deltaSeconds) {
    if (_isPaused ||
        deltaSeconds <= 0 ||
        _activeServices.isEmpty ||
        !(canProcessServices?.call() ?? true)) {
      return;
    }

    final completedCatIds = <String>[];
    for (final entry in _activeServices.entries) {
      entry.value.elapsed += deltaSeconds;
      if (entry.value.isCompleted) {
        completedCatIds.add(entry.key);
      }
    }
    for (final catId in completedCatIds) {
      _completeService(catId);
    }
  }

  double progressForCat(String catId) {
    return _activeServices[catId]?.progress ?? 0;
  }

  void pause() {
    _isPaused = true;
  }

  void resume() {
    _isPaused = false;
  }

  void cancelAll() {
    for (final active in _activeServices.values) {
      final cat = _catController.findById(active.catId);
      if (cat?.state == CatState.beingServed) {
        cat?.state = CatState.waiting;
      }
      _facilityController.releaseFacility(active.facilityId);
    }
    _activeServices.clear();
    _isPaused = false;
  }

  ServiceStartResult _invalid(ServiceStartResult result, String message) {
    onInvalidService?.call(message);
    return result;
  }

  void _completeService(String catId) {
    final active = _activeServices.remove(catId);
    if (active == null) {
      return;
    }

    final cat = _catController.findById(catId);
    final facility = _facilityController.findById(active.facilityId);
    if (cat == null || facility == null) {
      _facilityController.releaseFacility(active.facilityId);
      return;
    }

    final completedService = cat.currentRequestedService;
    if (completedService == null) {
      _facilityController.releaseFacility(facility.id);
      return;
    }
    final completed = cat.completeService();
    _facilityController.releaseFacility(facility.id);
    if (!completed) {
      return;
    }

    final patienceBonus = (cat.patience / GameConfig.patienceBonusDivisor)
        .round();
    final isCatFullyServed = cat.hasCompletedAllServices;
    final comboBonus = isCatFullyServed
        ? _comboController?.registerServiceCompleted() ?? 0
        : 0;
    final chainBonus = isCatFullyServed
        ? switch (cat.serviceQueue.length) {
            2 => 10,
            3 => 20,
            _ => 0,
          }
        : 0;
    final personality = CatPersonalityConfigs.forPersonality(cat.personality);
    final baseReward =
        _level.serviceForType(completedService)?.baseReward ?? cat.reward;
    final personalityReward =
        (baseReward * personality.rewardMultiplierFor(completedService))
            .round();
    final reward = personalityReward + patienceBonus + comboBonus + chainBonus;
    final completion = ServiceCompletion(
      cat: cat,
      facility: facility,
      reward: reward,
      completedService: completedService,
      isCatFullyServed: isCatFullyServed,
      comboBonus: comboBonus,
      chainBonus: chainBonus,
    );
    _onCompleted?.call(completion);
    onServiceCompleted?.call(cat.id, reward);
  }
}
