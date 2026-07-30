import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'config/level_config.dart';
import 'controllers/cat_controller.dart';
import 'controllers/combo_controller.dart';
import 'controllers/facility_controller.dart';
import 'controllers/game_controller.dart';
import 'controllers/game_hud_controller.dart';
import 'controllers/selection_controller.dart';
import 'controllers/service_controller.dart';
import 'controllers/spawn_controller.dart';
import 'enums/cat_state.dart';
import 'enums/game_status.dart';
import 'enums/service_type.dart';
import 'models/cat_model.dart';
import 'models/facility_model.dart';
import 'models/game_session_model.dart';
import 'models/level_model.dart';
import 'views/components/cat_component.dart';
import 'views/components/coin_effect_component.dart';
import 'views/components/combo_effect_component.dart';
import 'views/components/facility_component.dart';
import 'views/components/floating_text_component.dart';
import 'views/components/queue_area_component.dart';
import 'views/components/room_component.dart';

class CatHotelGame extends FlameGame {
  CatHotelGame({
    LevelModel? level,
    Map<ServiceType, int>? facilityLevels,
    this.onLevelFinished,
  }) : facilityLevels = Map.unmodifiable(facilityLevels ?? const {}),
       level = level ?? LevelConfig.levelOne,
       super(
         camera: CameraComponent.withFixedResolution(
           width: virtualWidth,
           height: virtualHeight,
         ),
       );

  static const double virtualWidth = 1280;
  static const double virtualHeight = 720;

  static const hudOverlayId = 'hud';
  static const pauseOverlayId = 'pause';
  static const gameOverOverlayId = 'gameOver';
  static const levelCompleteOverlayId = 'levelComplete';
  static const tutorialOverlayId = 'tutorial';

  final LevelModel level;
  final Map<ServiceType, int> facilityLevels;
  final void Function(GameSessionModel session, int highestCombo)?
  onLevelFinished;

  late final CatController catController;
  late final FacilityController facilityController;
  late final SelectionController selectionController;
  late final ComboController comboController;
  late final GameHudController hudController;
  late final GameController gameController;
  late final ServiceController serviceController;
  late final SpawnController spawnController;

  final Map<String, CatComponent> _catComponents = {};
  final Map<String, FacilityComponent> _facilityComponents = {};
  final Set<String> _exitingCatIds = {};

  late final RoomComponent _room;
  late final QueueAreaComponent _queueArea;
  late final TextComponent _feedbackText;
  double _feedbackTimer = 0;
  bool _resultOverlayShown = false;

  @override
  Color backgroundColor() => const Color(0xFF3E302C);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder
      ..anchor = Anchor.topLeft
      ..position = Vector2.zero();

    catController = CatController(
      patienceDecreasePerSecond: level.patienceDecreasePerSecond,
    );
    facilityController = FacilityController(_createFacilities());
    selectionController = SelectionController(catController: catController);

    final session = GameSessionModel(level: level);
    hudController = GameHudController(session);
    comboController = ComboController(hudController: hudController);
    gameController = GameController(
      session: session,
      catController: catController,
      hudController: hudController,
      comboController: comboController,
      onGameFinished: (_) {
        onLevelFinished?.call(session, comboController.highestCombo);
      },
    );
    serviceController = ServiceController(
      catController: catController,
      facilityController: facilityController,
      selectionController: selectionController,
      level: level,
      comboController: comboController,
      onCompleted: _handleServiceCompletion,
      canProcessServices: () => gameController.isPlaying,
    );
    spawnController = SpawnController(
      catController: catController,
      level: level,
    );

    final worldSize = size.clone();
    _room = RoomComponent(roomSize: worldSize);
    await world.add(_room);

    _queueArea = QueueAreaComponent(
      position: Vector2(24, 94),
      size: Vector2(330, worldSize.y - 118),
    );
    await world.add(_queueArea);

    _feedbackText = TextComponent(
      text: 'Tap kucing, lalu tap fasilitas yang cocok',
      anchor: Anchor.topCenter,
      position: Vector2(worldSize.x / 2, 76),
      priority: 100,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFB55536),
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    await world.add(_feedbackText);

    for (var index = 0; index < facilityController.facilities.length; index++) {
      await _addFacility(facilityController.facilities[index], index);
    }

    _layoutWorld(worldSize);
    gameController.startGame();
    spawnController.start();
    if (!overlays.isActive(hudOverlayId)) {
      overlays.add(hudOverlayId);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isLoaded) {
      return;
    }

    if (gameController.isPlaying) {
      for (final cat in spawnController.update(dt)) {
        _addCat(cat);
      }
      serviceController.update(dt);
      gameController.update(dt);
      _updateLeavingCats();
      _reflowWaitingCats();
      _showResultOverlayIfNeeded();
    }

    if (_feedbackTimer > 0) {
      _feedbackTimer -= dt;
      if (_feedbackTimer <= 0) {
        _feedbackText.text = '';
      }
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      _layoutWorld(this.size);
    }
  }

  void pauseGame() {
    if (!gameController.isPlaying) {
      return;
    }
    gameController.pauseGame();
    spawnController.pause();
    serviceController.pause();
    if (!overlays.isActive(pauseOverlayId)) {
      overlays.add(pauseOverlayId);
    }
    pauseEngine();
  }

  void resumeGame() {
    if (gameController.session.status != GameStatus.paused) {
      return;
    }
    resumeEngine();
    overlays.remove(pauseOverlayId);
    gameController.resumeGame();
    spawnController.resume();
    serviceController.resume();
  }

  void showTutorial() {
    if (!gameController.isPlaying || overlays.isActive(tutorialOverlayId)) {
      return;
    }
    gameController.pauseGame();
    spawnController.pause();
    serviceController.pause();
    overlays.add(tutorialOverlayId);
    pauseEngine();
  }

  void finishTutorial() {
    if (!overlays.isActive(tutorialOverlayId)) {
      return;
    }
    resumeEngine();
    overlays.remove(tutorialOverlayId);
    gameController.resumeGame();
    spawnController.resume();
    serviceController.resume();
  }

  Future<void> restartGame() async {
    if (!isLoaded) {
      return;
    }
    resumeEngine();
    overlays
      ..remove(pauseOverlayId)
      ..remove(gameOverOverlayId)
      ..remove(levelCompleteOverlayId)
      ..remove(tutorialOverlayId);

    serviceController.cancelAll();
    spawnController.reset();
    selectionController.clearSelection();
    for (final component in _catComponents.values) {
      component.removeFromParent();
    }
    _catComponents.clear();
    _exitingCatIds.clear();
    facilityController.releaseAll();

    gameController.restartGame();
    _resultOverlayShown = false;
    _showFeedback('Level dimulai ulang — semangat!');
    spawnController.start();
  }

  void selectCat(String catId) {
    if (!gameController.isPlaying) {
      return;
    }
    if (selectionController.selectCatById(catId)) {
      _showFeedback('Kucing dipilih — pilih fasilitas yang cocok');
    }
  }

  void useFacility(String facilityId) {
    if (!gameController.isPlaying) {
      return;
    }

    final selectedCatId = selectionController.selectedCatId;
    final result = serviceController.startService(facilityId: facilityId);
    if (result == ServiceStartResult.started && selectedCatId != null) {
      final facilityComponent = _facilityComponents[facilityId];
      final catComponent = _catComponents[selectedCatId];
      if (facilityComponent != null && catComponent != null) {
        catComponent.moveTo(facilityComponent.servicePosition);
      }
      _showFeedback('Layanan dimulai!');
      return;
    }

    final message = switch (result) {
      ServiceStartResult.noCatSelected => 'Pilih kucing terlebih dahulu',
      ServiceStartResult.catUnavailable => 'Kucing itu tidak dapat dilayani',
      ServiceStartResult.facilityUnavailable => 'Fasilitas sedang digunakan',
      ServiceStartResult.serviceMismatch => 'Fasilitas tidak sesuai permintaan',
      ServiceStartResult.facilityLevelTooLow =>
        'Kucing picky ingin fasilitas level lebih tinggi',
      ServiceStartResult.started => '',
    };
    final facilityComponent = _facilityComponents[facilityId];
    facilityComponent?.showInvalidFeedback();
    if (facilityComponent != null) {
      world.add(
        FloatingTextComponent(
          text: message,
          position: facilityComponent.position - Vector2(0, 76),
          color: const Color(0xFFE96868),
          fontSize: 18,
        ),
      );
    }
    _showFeedback(message);
  }

  List<FacilityModel> _createFacilities() {
    final facilities = <FacilityModel>[];
    for (final entry in level.facilityCounts.entries) {
      for (var index = 0; index < entry.value; index++) {
        facilities.add(
          FacilityModel(
            id: '${entry.key.name}-${index + 1}',
            serviceType: entry.key,
            level: facilityLevels[entry.key] ?? 1,
          ),
        );
      }
    }
    return facilities;
  }

  Future<void> _addCat(CatModel cat) async {
    if (_catComponents.containsKey(cat.id)) {
      return;
    }
    final component = CatComponent(
      cat: cat,
      position: _queuePosition(_waitingCatIndex(cat.id)),
      onPressed: selectCat,
    );
    _catComponents[cat.id] = component;
    await world.add(component);
  }

  Future<void> _addFacility(FacilityModel facility, int index) async {
    final component = FacilityComponent(
      facility: facility,
      serviceController: serviceController,
      position: _facilityPosition(index, size),
      onPressed: useFacility,
    );
    _facilityComponents[facility.id] = component;
    await world.add(component);
  }

  void _handleServiceCompletion(ServiceCompletion completion) {
    if (completion.isCatFullyServed) {
      gameController.registerServedCat();
    }
    gameController.addReward(completion.reward);
    final component = _catComponents[completion.cat.id];
    final effectPosition =
        component?.position.clone() ??
        _facilityComponents[completion.facility.id]?.position.clone() ??
        size / 2;
    world.add(
      CoinEffectComponent(reward: completion.reward, position: effectPosition),
    );
    _facilityComponents[completion.facility.id]?.playCompletionEffect();
    if (completion.isCatFullyServed && comboController.combo > 1) {
      world.add(
        ComboEffectComponent(
          combo: comboController.combo,
          position: Vector2(size.x / 2, 180),
        ),
      );
    }
    if (completion.isCatFullyServed) {
      final bonusText = completion.chainBonus > 0
          ? ' termasuk bonus rangkaian +${completion.chainBonus}'
          : '';
      _showFeedback('+${completion.reward} koin$bonusText!');
      return;
    }

    final nextService = completion.cat.currentRequestedService;
    _showFeedback(
      '+${completion.reward} koin • lanjut ke ${_serviceLabel(nextService)}',
    );
    _reflowWaitingCats();
  }

  String _serviceLabel(ServiceType? type) => switch (type) {
    ServiceType.feeding => 'makan',
    ServiceType.cleaning => 'bersih-bersih',
    ServiceType.playing => 'bermain',
    null => 'layanan berikutnya',
  };

  void _updateLeavingCats() {
    for (final cat in catController.getCatsReadyToLeave()) {
      if (!_exitingCatIds.add(cat.id)) {
        continue;
      }

      final component = _catComponents[cat.id];
      if (component == null || component.isRemoving) {
        _finishCatExit(cat.id);
        continue;
      }
      component.startExit(onComplete: () => _finishCatExit(cat.id));
    }
  }

  void _finishCatExit(String catId) {
    catController.markLeaving(catId);
    _catComponents.remove(catId)?.removeFromParent();
    catController.removeCat(catId);
    _exitingCatIds.remove(catId);
    _reflowWaitingCats();
  }

  void _reflowWaitingCats() {
    var index = 0;
    for (final cat in catController.cats) {
      if (cat.state != CatState.waiting && cat.state != CatState.selected) {
        continue;
      }
      _catComponents[cat.id]?.moveTo(_queuePosition(index));
      index += 1;
    }
  }

  int _waitingCatIndex(String catId) {
    var index = 0;
    for (final cat in catController.cats) {
      if (cat.id == catId) {
        return index;
      }
      if (cat.state == CatState.waiting || cat.state == CatState.selected) {
        index += 1;
      }
    }
    return index;
  }

  Vector2 _queuePosition(int index) {
    return _queueArea.positionFor(index);
  }

  Vector2 _facilityPosition(int index, Vector2 worldSize) {
    final facilityCount = facilityController.facilities.length;
    final areaLeft = _queueArea.position.x + _queueArea.size.x + 52;
    final areaRight = worldSize.x - 38;
    final spacing = (areaRight - areaLeft) / facilityCount;
    return Vector2(areaLeft + spacing * (index + 0.5), worldSize.y - 92);
  }

  void _layoutWorld(Vector2 worldSize) {
    _room.size = worldSize;
    _queueArea
      ..position = Vector2(24, 94)
      ..size = Vector2(330, worldSize.y - 118);
    _feedbackText.position = Vector2(worldSize.x / 2, 76);

    final facilities = facilityController.facilities;
    for (var index = 0; index < facilities.length; index++) {
      final component = _facilityComponents[facilities[index].id];
      if (component == null || component.isRemoving) {
        continue;
      }
      component.position = _facilityPosition(index, worldSize);
      final activeCatId = facilities[index].activeCatId;
      if (activeCatId != null) {
        _catComponents[activeCatId]?.moveTo(component.servicePosition);
      }
    }
    _reflowWaitingCats();
  }

  void _showFeedback(String message) {
    _feedbackText.text = message;
    _feedbackTimer = 2;
  }

  void _showResultOverlayIfNeeded() {
    if (_resultOverlayShown) {
      return;
    }
    final status = gameController.session.status;
    if (status == GameStatus.completed) {
      _resultOverlayShown = true;
      if (!overlays.isActive(levelCompleteOverlayId)) {
        overlays.add(levelCompleteOverlayId);
      }
    } else if (status == GameStatus.gameOver) {
      _resultOverlayShown = true;
      if (!overlays.isActive(gameOverOverlayId)) {
        overlays.add(gameOverOverlayId);
      }
    }
  }

  @override
  void onRemove() {
    serviceController.cancelAll();
    spawnController.stop();
    hudController.dispose();
    super.onRemove();
  }
}
