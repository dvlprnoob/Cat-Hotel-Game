import 'dart:async';

import 'package:flutter/material.dart';

import '../game/config/level_config.dart';
import '../game/controllers/level_controller.dart';
import '../game/controllers/tutorial_controller.dart';
import '../game/models/player_model.dart';
import '../game/services/storage_service.dart';
import 'routes.dart';
import 'theme.dart';

class CatHotelRushApp extends StatefulWidget {
  const CatHotelRushApp({super.key});

  @override
  State<CatHotelRushApp> createState() => _CatHotelRushAppState();
}

class _CatHotelRushAppState extends State<CatHotelRushApp> {
  late final StorageService _storageService = StorageService();
  late final LevelController _levelController = LevelController(
    LevelConfig.levels,
    player: PlayerModel(),
    storageService: _storageService,
  );
  late final TutorialController _tutorialController = TutorialController(
    storageService: _storageService,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_levelController.loadProgress());
  }

  @override
  void dispose() {
    _levelController.dispose();
    _tutorialController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cat Hotel Rush',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppRoutes.mainMenu,
      onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(
        settings,
        levelController: _levelController,
        tutorialController: _tutorialController,
      ),
    );
  }
}
