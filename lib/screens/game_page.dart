import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../game/cat_hotel_game.dart';
import '../game/controllers/level_controller.dart';
import '../game/controllers/tutorial_controller.dart';
import '../game/enums/game_status.dart';
import '../game/models/game_session_model.dart';
import '../game/models/level_model.dart';
import '../game/views/hud/game_hud.dart';
import '../game/views/overlays/game_over_overlay.dart';
import '../game/views/overlays/level_complete_overlay.dart';
import '../game/views/overlays/pause_overlay.dart';
import '../game/views/overlays/tutorial_overlay.dart';

class GamePage extends StatefulWidget {
  const GamePage({
    required this.initialLevel,
    required this.levelController,
    required this.tutorialController,
    super.key,
  });

  final LevelModel initialLevel;
  final LevelController levelController;
  final TutorialController tutorialController;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with WidgetsBindingObserver {
  late LevelModel _currentLevel;
  late CatHotelGame _game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentLevel = widget.initialLevel;
    _game = _createGame(_currentLevel);
    unawaited(_showTutorialIfNeeded(_game));
  }

  CatHotelGame _createGame(LevelModel level) {
    return CatHotelGame(
      level: level,
      facilityLevels: widget.levelController.player.facilityLevels,
      onLevelFinished: _handleLevelFinished,
    );
  }

  Future<void> _showTutorialIfNeeded(CatHotelGame game) async {
    await game.loaded;
    await widget.tutorialController.load();
    if (!mounted ||
        !identical(game, _game) ||
        _currentLevel.number != 1 ||
        widget.tutorialController.isCompleted.value) {
      return;
    }
    game.showTutorial();
  }

  void _handleLevelFinished(GameSessionModel session, int highestCombo) {
    widget.levelController.completeLevel(
      levelNumber: session.level.number,
      earnedCoins: session.earnedCoins,
      servedCats: session.servedCats,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        _game.isLoaded &&
        _game.gameController.isPlaying) {
      _game.pauseGame();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _restart() {
    unawaited(_game.restartGame());
  }

  void _playNextLevel() {
    final nextLevel = widget.levelController.nextLevel(_currentLevel.number);
    if (nextLevel == null) {
      _exitToLevels();
      return;
    }
    setState(() {
      _currentLevel = nextLevel;
      _game = _createGame(nextLevel);
    });
  }

  void _finishTutorial() {
    _game.finishTutorial();
    unawaited(widget.tutorialController.complete());
  }

  void _exitToMenu() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.mainMenu, (route) => false);
  }

  void _exitToLevels() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.levels, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<CatHotelGame>(
        key: ValueKey(_game),
        game: _game,
        loadingBuilder: (context) => const ColoredBox(
          color: Color(0xFFFFF5DE),
          child: Center(child: CircularProgressIndicator()),
        ),
        overlayBuilderMap: {
          CatHotelGame.hudOverlayId: (context, game) =>
              GameHud(controller: game.hudController, onPause: game.pauseGame),
          CatHotelGame.pauseOverlayId: (context, game) => PauseOverlay(
            onResume: game.resumeGame,
            onRestart: _restart,
            onExit: _exitToMenu,
            musicEnabled: widget.levelController.player.isMusicEnabled,
            soundEnabled: widget.levelController.player.isSoundEffectEnabled,
            onMusicChanged: (value) {
              widget.levelController.updateSettings(musicEnabled: value);
            },
            onSoundChanged: (value) {
              widget.levelController.updateSettings(soundEnabled: value);
            },
          ),
          CatHotelGame.gameOverOverlayId: (context, game) => GameOverOverlay(
            earnedCoins: game.gameController.session.earnedCoins,
            targetCoins: game.gameController.session.targetCoins,
            onRestart: _restart,
            onExit: _exitToMenu,
          ),
          CatHotelGame.levelCompleteOverlayId: (context, game) =>
              LevelCompleteOverlay(
                earnedCoins: game.gameController.session.earnedCoins,
                targetCoins: game.gameController.session.targetCoins,
                servedCats: game.gameController.session.servedCats,
                angryCats: game.gameController.session.angryCats,
                highestCombo: game.comboController.highestCombo,
                stars: widget.levelController.starsFor(_currentLevel.number),
                onNextLevel:
                    game.gameController.session.status == GameStatus.completed
                    ? _playNextLevel
                    : null,
                onRestart: _restart,
                onExit: _exitToMenu,
              ),
          CatHotelGame.tutorialOverlayId: (context, game) =>
              TutorialOverlay(onCompleted: _finishTutorial),
        },
      ),
    );
  }
}
