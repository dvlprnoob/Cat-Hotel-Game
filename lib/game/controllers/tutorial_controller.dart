import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

class TutorialController {
  TutorialController({required StorageService storageService})
    : _storageService = storageService;

  final StorageService _storageService;
  final ValueNotifier<bool> isCompleted = ValueNotifier(false);
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    if (_isLoaded) {
      return;
    }
    isCompleted.value = await _storageService.isTutorialCompleted();
    _isLoaded = true;
  }

  Future<void> complete() async {
    isCompleted.value = true;
    await _storageService.setTutorialCompleted(true);
  }

  void dispose() {
    isCompleted.dispose();
  }
}
