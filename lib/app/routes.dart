import 'package:flutter/material.dart';

import '../game/controllers/level_controller.dart';
import '../game/controllers/tutorial_controller.dart';
import '../screens/game_page.dart';
import '../screens/facility_upgrade_page.dart';
import '../screens/level_selection_page.dart';
import '../screens/main_menu_page.dart';
import '../screens/settings_page.dart';

class AppRoutes {
  const AppRoutes._();

  static const mainMenu = '/';
  static const levels = '/levels';
  static const game = '/game';
  static const settings = '/settings';
  static const upgrades = '/upgrades';

  static Route<void> onGenerateRoute(
    RouteSettings settings, {
    required LevelController levelController,
    required TutorialController tutorialController,
  }) {
    final requestedLevel = settings.arguments is int
        ? settings.arguments! as int
        : 1;
    final level =
        levelController.findLevel(requestedLevel) ??
        levelController.levels.first;
    final page = switch (settings.name) {
      levels => LevelSelectionPage(levelController: levelController),
      game => GamePage(
        initialLevel: level,
        levelController: levelController,
        tutorialController: tutorialController,
      ),
      AppRoutes.settings => SettingsPage(levelController: levelController),
      upgrades => FacilityUpgradePage(levelController: levelController),
      _ => MainMenuPage(levelController: levelController),
    };
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }
}
