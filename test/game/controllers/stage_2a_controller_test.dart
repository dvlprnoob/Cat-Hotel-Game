import 'package:cat_hotel_rush/game/config/level_config.dart';
import 'package:cat_hotel_rush/game/controllers/cat_controller.dart';
import 'package:cat_hotel_rush/game/controllers/game_controller.dart';
import 'package:cat_hotel_rush/game/controllers/game_hud_controller.dart';
import 'package:cat_hotel_rush/game/controllers/selection_controller.dart';
import 'package:cat_hotel_rush/game/enums/cat_state.dart';
import 'package:cat_hotel_rush/game/enums/game_status.dart';
import 'package:cat_hotel_rush/game/enums/service_type.dart';
import 'package:cat_hotel_rush/game/models/cat_model.dart';
import 'package:cat_hotel_rush/game/models/game_session_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CatController', () {
    test('reduces patience only while a cat is waiting', () {
      final controller = CatController(patienceDecreasePerSecond: 4);
      final waiting = _cat('waiting');
      final beingServed = _cat('served', state: CatState.beingServed);
      controller
        ..addCat(waiting)
        ..addCat(beingServed)
        ..updatePatience(2);

      expect(waiting.patience, 92);
      expect(beingServed.patience, 100);
    });

    test('registers an angry cat once and marks it ready to leave', () {
      var angryEvents = 0;
      final controller = CatController(
        patienceDecreasePerSecond: 4,
        onCatBecameAngry: (_) => angryEvents += 1,
      );
      final cat = _cat('impatient', patience: 4);
      controller.addCat(cat);

      controller
        ..updatePatience(1)
        ..updatePatience(1);

      expect(cat.state, CatState.angry);
      expect(angryEvents, 1);
      expect(controller.getCatsReadyToLeave(), contains(cat));
    });
  });

  group('SelectionController', () {
    test('changes selection and emits callbacks', () {
      final cats = CatController();
      final first = _cat('first');
      final second = _cat('second');
      cats
        ..addCat(first)
        ..addCat(second);
      final changes = <String?>[];
      final selection = SelectionController(
        catController: cats,
        onSelectionChanged: (cat) => changes.add(cat?.id),
      );

      expect(selection.selectCat(first), isTrue);
      expect(selection.selectCat(second), isTrue);
      expect(first.state, CatState.waiting);
      expect(selection.isSelected(second.id), isTrue);

      selection.clearSelection();
      expect(changes, ['first', 'second', null]);
    });

    test('rejects a cat that is being served', () {
      final cats = CatController();
      final cat = _cat('busy', state: CatState.beingServed);
      cats.addCat(cat);
      final selection = SelectionController(catController: cats);

      expect(selection.selectCat(cat), isFalse);
      expect(selection.selectedCat, isNull);
    });
  });

  group('GameController', () {
    test('pauses, resumes, and restarts the level state', () {
      final fixture = _gameFixture();
      fixture.game.startGame();
      fixture.game
        ..addReward(40)
        ..registerServedCat()
        ..pauseGame();

      expect(fixture.session.status, GameStatus.paused);
      expect(fixture.hud.status.value, GameStatus.paused);

      fixture.game
        ..resumeGame()
        ..restartGame();

      expect(fixture.session.status, GameStatus.playing);
      expect(fixture.session.earnedCoins, 0);
      expect(fixture.session.servedCats, 0);
      expect(fixture.session.remainingTime, LevelConfig.levelOne.duration);
      fixture.hud.dispose();
    });

    test('wins at target and only emits finish once', () {
      var finishCount = 0;
      final fixture = _gameFixture(onGameFinished: (_) => finishCount += 1);
      fixture.game.startGame();

      fixture.game
        ..addReward(LevelConfig.levelOne.targetCoins)
        ..finishGame()
        ..finishGame();

      expect(fixture.session.status, GameStatus.completed);
      expect(fixture.game.hasFinished, isTrue);
      expect(finishCount, 1);
      expect(fixture.hud.levelProgress.value, 1);
      fixture.hud.dispose();
    });

    test('loses when time ends below target', () {
      final fixture = _gameFixture(remainingTime: const Duration(seconds: 1));
      fixture.game
        ..startGame()
        ..update(1);

      expect(fixture.session.status, GameStatus.gameOver);
      fixture.hud.dispose();
    });

    test('restart allows a finished level to run again', () {
      final fixture = _gameFixture(remainingTime: const Duration(seconds: 1));
      fixture.game
        ..startGame()
        ..update(1)
        ..restartGame();

      expect(fixture.game.hasFinished, isFalse);
      expect(fixture.game.isPlaying, isTrue);
      fixture.hud.dispose();
    });
  });

  test('GameHudController exposes seconds, combo, and target progress', () {
    final session = GameSessionModel(
      level: LevelConfig.levelOne,
      earnedCoins: LevelConfig.levelOne.targetCoins ~/ 2,
    );
    final hud = GameHudController(session);

    hud.updateCombo(9);

    expect(hud.remainingSeconds.value, 90);
    expect(hud.combo.value, 5);
    expect(hud.levelProgress.value, 0.5);
    hud.dispose();
  });
}

CatModel _cat(
  String id, {
  CatState state = CatState.waiting,
  double patience = 100,
}) {
  return CatModel(
    id: id,
    name: 'Test Cat',
    requestedService: ServiceType.feeding,
    variant: 'orange',
    state: state,
    patience: patience,
  );
}

_GameFixture _gameFixture({
  Duration? remainingTime,
  void Function(GameStatus status)? onGameFinished,
}) {
  final cats = CatController();
  final session = GameSessionModel(
    level: LevelConfig.levelOne,
    remainingTime: remainingTime,
  );
  final hud = GameHudController(session);
  final game = GameController(
    session: session,
    catController: cats,
    hudController: hud,
    onGameFinished: onGameFinished,
  );
  return _GameFixture(session: session, hud: hud, game: game);
}

class _GameFixture {
  const _GameFixture({
    required this.session,
    required this.hud,
    required this.game,
  });

  final GameSessionModel session;
  final GameHudController hud;
  final GameController game;
}
