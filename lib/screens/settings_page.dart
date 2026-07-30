import 'package:flutter/material.dart';

import '../game/controllers/level_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({required this.levelController, super.key});

  final LevelController levelController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: levelController.revision,
      builder: (context, revision, child) {
        final player = levelController.player;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Pengaturan'),
            backgroundColor: Colors.transparent,
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    children: [
                      Card(
                        child: Column(
                          children: [
                            SwitchListTile(
                              value: player.isMusicEnabled,
                              onChanged: (value) => levelController
                                  .updateSettings(musicEnabled: value),
                              secondary: const Icon(Icons.music_note_rounded),
                              title: const Text('Musik'),
                              subtitle: const Text('Musik latar permainan'),
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              value: player.isSoundEffectEnabled,
                              onChanged: (value) => levelController
                                  .updateSettings(soundEnabled: value),
                              secondary: const Icon(Icons.volume_up_rounded),
                              title: const Text('Efek Suara'),
                              subtitle: const Text('Suara tombol dan reward'),
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              value: player.isVibrationEnabled,
                              onChanged: (value) => levelController
                                  .updateSettings(vibrationEnabled: value),
                              secondary: const Icon(Icons.vibration_rounded),
                              title: const Text('Getaran'),
                              subtitle: const Text(
                                'Umpan balik saat tombol ditekan',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _Statistic(
                                icon: Icons.sports_esports_rounded,
                                value: '${player.levelsPlayed}',
                                label: 'Level dimainkan',
                              ),
                              _Statistic(
                                icon: Icons.pets_rounded,
                                value: '${player.totalCatsServed}',
                                label: 'Kucing dilayani',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Statistic extends StatelessWidget {
  const _Statistic({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 30, color: const Color(0xFFFF7E67)),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
