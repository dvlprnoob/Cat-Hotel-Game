import 'package:flutter/services.dart';

class HapticService {
  HapticService({this.enabled = true});

  bool enabled;

  Future<void> selection() => _run(HapticFeedback.selectionClick);

  Future<void> success() => _run(HapticFeedback.mediumImpact);

  Future<void> warning() => _run(HapticFeedback.heavyImpact);

  Future<void> _run(Future<void> Function() feedback) async {
    if (!enabled) {
      return;
    }
    try {
      await feedback();
    } on Object {
      // Desktop/web dan beberapa perangkat tidak menyediakan motor getar.
    }
  }
}
