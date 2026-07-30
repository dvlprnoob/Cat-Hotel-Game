import 'package:flutter/foundation.dart';

import '../enums/game_status.dart';
import '../models/game_session_model.dart';

class GameHudController {
  GameHudController(GameSessionModel session)
    : coins = ValueNotifier(session.earnedCoins),
      targetCoins = ValueNotifier(session.targetCoins),
      remainingSeconds = ValueNotifier(session.remainingTime.inSeconds),
      servedCats = ValueNotifier(session.servedCats),
      angryCats = ValueNotifier(session.angryCats),
      combo = ValueNotifier(0),
      levelProgress = ValueNotifier(_calculateProgress(session)),
      status = ValueNotifier(session.status);

  final ValueNotifier<int> coins;
  final ValueNotifier<int> targetCoins;
  final ValueNotifier<int> remainingSeconds;
  final ValueNotifier<int> servedCats;
  final ValueNotifier<int> angryCats;
  final ValueNotifier<int> combo;
  final ValueNotifier<double> levelProgress;
  final ValueNotifier<GameStatus> status;

  ValueNotifier<int> get earnedCoins => coins;

  void sync(GameSessionModel session) {
    coins.value = session.earnedCoins;
    targetCoins.value = session.targetCoins;
    remainingSeconds.value = session.remainingTime.inSeconds;
    servedCats.value = session.servedCats;
    angryCats.value = session.angryCats;
    levelProgress.value = _calculateProgress(session);
    status.value = session.status;
  }

  void updateCombo(int value) {
    combo.value = value.clamp(0, 5);
  }

  void dispose() {
    coins.dispose();
    targetCoins.dispose();
    remainingSeconds.dispose();
    servedCats.dispose();
    angryCats.dispose();
    combo.dispose();
    levelProgress.dispose();
    status.dispose();
  }

  static double _calculateProgress(GameSessionModel session) {
    if (session.targetCoins <= 0) {
      return 0;
    }
    return (session.earnedCoins / session.targetCoins).clamp(0, 1);
  }
}
