import '../enums/game_status.dart';
import '../models/game_session_model.dart';
import 'cat_controller.dart';
import 'combo_controller.dart';
import 'game_hud_controller.dart';

class GameController {
  GameController({
    required this.session,
    required CatController catController,
    required GameHudController hudController,
    this.onGameFinished,
    ComboController? comboController,
  }) : _catController = catController,
       _hudController = hudController,
       _comboController = comboController;

  final GameSessionModel session;
  final CatController _catController;
  final GameHudController _hudController;
  final ComboController? _comboController;
  final void Function(GameStatus status)? onGameFinished;
  bool _hasFinished = false;

  bool get isPlaying => session.status == GameStatus.playing;
  bool get hasFinished => _hasFinished;

  void startGame() {
    if (session.status != GameStatus.ready) {
      return;
    }
    session.status = GameStatus.playing;
    _hudController.sync(session);
  }

  void pauseGame() {
    if (session.status == GameStatus.playing) {
      session.status = GameStatus.paused;
      _hudController.sync(session);
    }
  }

  void resumeGame() {
    if (session.status == GameStatus.paused) {
      session.status = GameStatus.playing;
      _hudController.sync(session);
    }
  }

  void restartGame() {
    _catController.clear();
    session
      ..remainingTime = session.level.duration
      ..earnedCoins = 0
      ..servedCats = 0
      ..angryCats = 0
      ..status = GameStatus.playing;
    _hasFinished = false;
    _comboController?.reset();
    if (_comboController == null) {
      _hudController.updateCombo(0);
    }
    _hudController.sync(session);
  }

  void update(double deltaSeconds) {
    if (!isPlaying || deltaSeconds <= 0) {
      return;
    }

    final elapsed = Duration(
      microseconds: (deltaSeconds * Duration.microsecondsPerSecond).round(),
    );
    final nextTime = session.remainingTime - elapsed;
    session.remainingTime = nextTime.isNegative ? Duration.zero : nextTime;
    _comboController?.update(deltaSeconds);

    final newlyAngryCats = _catController.reduceWaitingPatience(
      deltaSeconds: deltaSeconds,
      decreasePerSecond: session.level.patienceDecreasePerSecond,
    );
    for (final _ in newlyAngryCats) {
      registerAngryCat();
    }

    if (session.isTimeUp) {
      finishGame();
    }
    _hudController.sync(session);
  }

  void addReward(int reward) {
    if (!isPlaying || reward <= 0) {
      return;
    }

    session.earnedCoins += reward;
    _hudController.sync(session);
    if (session.hasReachedTarget) {
      finishGame();
    }
  }

  void registerServedCat() {
    if (!isPlaying) {
      return;
    }
    session.servedCats += 1;
    _hudController.sync(session);
  }

  void registerAngryCat() {
    if (!isPlaying) {
      return;
    }
    session.angryCats += 1;
    _comboController?.registerAngryCat();
    if (_comboController == null) {
      _hudController.updateCombo(0);
    }
    _hudController.sync(session);
  }

  void finishGame() {
    if (_hasFinished) {
      return;
    }
    if (!session.hasReachedTarget && !session.isTimeUp) {
      return;
    }

    _hasFinished = true;
    session.status = session.hasReachedTarget
        ? GameStatus.completed
        : GameStatus.gameOver;
    _hudController.sync(session);
    onGameFinished?.call(session.status);
  }
}
