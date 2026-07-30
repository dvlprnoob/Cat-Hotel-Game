import 'package:cat_hotel_rush/game/controllers/tutorial_controller.dart';
import 'package:cat_hotel_rush/game/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('tutorial completion persists through StorageService', () async {
    SharedPreferences.setMockInitialValues({});
    final first = TutorialController(storageService: StorageService());
    await first.load();
    expect(first.isCompleted.value, isFalse);

    await first.complete();
    expect(first.isCompleted.value, isTrue);
    first.dispose();

    final second = TutorialController(storageService: StorageService());
    await second.load();
    expect(second.isCompleted.value, isTrue);
    second.dispose();
  });
}
