import 'game_hud_controller.dart';

class ComboController {
  ComboController({required GameHudController hudController})
    : _hudController = hudController;

  static const int maximumCombo = 5;
  static const double resetAfterSeconds = 8;
  static const Map<int, int> _bonuses = {1: 0, 2: 2, 3: 5, 4: 8, 5: 12};

  final GameHudController _hudController;
  int _combo = 0;
  int _highestCombo = 0;
  double _secondsSinceLastCompletion = 0;

  int get combo => _combo;
  int get highestCombo => _highestCombo;
  int get currentBonus => _bonuses[_combo] ?? 0;

  int registerServiceCompleted() {
    _combo = (_combo + 1).clamp(0, maximumCombo);
    _highestCombo = _combo > _highestCombo ? _combo : _highestCombo;
    _secondsSinceLastCompletion = 0;
    _hudController.updateCombo(_combo);
    return currentBonus;
  }

  void registerAngryCat() {
    _resetCombo();
  }

  void update(double deltaSeconds) {
    if (_combo == 0 || deltaSeconds <= 0) {
      return;
    }
    _secondsSinceLastCompletion += deltaSeconds;
    if (_secondsSinceLastCompletion >= resetAfterSeconds) {
      _resetCombo();
    }
  }

  void reset() {
    _combo = 0;
    _highestCombo = 0;
    _secondsSinceLastCompletion = 0;
    _hudController.updateCombo(0);
  }

  void _resetCombo() {
    _combo = 0;
    _secondsSinceLastCompletion = 0;
    _hudController.updateCombo(0);
  }
}
