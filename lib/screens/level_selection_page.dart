import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../game/controllers/level_controller.dart';
import '../game/models/level_model.dart';

class LevelSelectionPage extends StatelessWidget {
  const LevelSelectionPage({required this.levelController, super.key});

  final LevelController levelController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: levelController.revision,
      builder: (context, revision, child) => Scaffold(
        appBar: AppBar(
          title: const Text('Pilih Level'),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 190).floor().clamp(3, 5);
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
                itemCount: levelController.levels.length,
                itemBuilder: (context, index) {
                  final level = levelController.levels[index];
                  return _LevelCard(
                    level: level,
                    stars: levelController.starsFor(level.number),
                    highScore: levelController.highScoreFor(level.number),
                    isLocked: !levelController.isUnlocked(level.number),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.game,
                      arguments: level.number,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.stars,
    required this.highScore,
    required this.isLocked,
    required this.onTap,
  });

  final LevelModel level;
  final int stars;
  final int highScore;
  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLocked ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isLocked
                    ? const Color(0xFFB8B2AA)
                    : AppTheme.mint,
                child: Icon(
                  isLocked ? Icons.lock_rounded : Icons.pets_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Level ${level.number}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '${level.duration.inSeconds}s • Target ${level.targetCoins}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (index) => Icon(
                    index < stars
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 18,
                    color: const Color(0xFFFFB84D),
                  ),
                ),
              ),
              Text(
                isLocked ? 'Terkunci' : 'High score: $highScore',
                style: TextStyle(
                  fontSize: 11,
                  color: isLocked ? Colors.grey : AppTheme.cocoa,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
