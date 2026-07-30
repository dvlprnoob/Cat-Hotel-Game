import 'dart:collection';

import '../config/cat_personality_config.dart';
import '../enums/cat_state.dart';
import '../models/cat_model.dart';

class CatController {
  CatController({this.patienceDecreasePerSecond = 4, this.onCatBecameAngry});

  final double patienceDecreasePerSecond;
  final void Function(CatModel cat)? onCatBecameAngry;
  final List<CatModel> _cats = [];
  final Set<String> _registeredAngryCatIds = {};

  UnmodifiableListView<CatModel> get cats => UnmodifiableListView(_cats);

  int get activeCatCount => _cats
      .where(
        (cat) =>
            cat.state != CatState.completed &&
            cat.state != CatState.angry &&
            cat.state != CatState.leaving,
      )
      .length;

  int get queuedCatCount => _cats
      .where(
        (cat) =>
            cat.state == CatState.waiting || cat.state == CatState.selected,
      )
      .length;

  void addCat(CatModel cat) {
    if (findById(cat.id) == null) {
      _cats.add(cat);
    }
  }

  CatModel? findById(String id) {
    for (final cat in _cats) {
      if (cat.id == id) {
        return cat;
      }
    }
    return null;
  }

  bool removeCat(String id) {
    final cat = findById(id);
    if (cat == null) {
      return false;
    }
    _registeredAngryCatIds.remove(id);
    return _cats.remove(cat);
  }

  void updatePatience(double deltaTime) {
    reduceWaitingPatience(
      deltaSeconds: deltaTime,
      decreasePerSecond: patienceDecreasePerSecond,
    );
  }

  List<CatModel> reduceWaitingPatience({
    required double deltaSeconds,
    required double decreasePerSecond,
  }) {
    if (deltaSeconds <= 0 || decreasePerSecond <= 0) {
      return const [];
    }

    final newlyAngryCats = <CatModel>[];
    for (final cat in _cats) {
      final previousState = cat.state;
      final personality = CatPersonalityConfigs.forPersonality(cat.personality);
      cat.reducePatience(
        deltaSeconds * decreasePerSecond * personality.patienceMultiplier,
      );
      if (previousState != CatState.angry &&
          cat.state == CatState.angry &&
          _registeredAngryCatIds.add(cat.id)) {
        newlyAngryCats.add(cat);
        onCatBecameAngry?.call(cat);
      }
    }
    return newlyAngryCats;
  }

  List<CatModel> getCatsReadyToLeave() {
    return _cats
        .where(
          (cat) =>
              cat.state == CatState.completed || cat.state == CatState.angry,
        )
        .toList(growable: false);
  }

  bool markLeaving(String id) {
    final cat = findById(id);
    if (cat == null ||
        (cat.state != CatState.completed && cat.state != CatState.angry)) {
      return false;
    }

    cat.state = CatState.leaving;
    return true;
  }

  void clear() {
    _cats.clear();
    _registeredAngryCatIds.clear();
  }
}
