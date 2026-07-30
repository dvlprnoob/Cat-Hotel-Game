import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../game/controllers/level_controller.dart';
import '../game/enums/service_type.dart';

class FacilityUpgradePage extends StatelessWidget {
  const FacilityUpgradePage({required this.levelController, super.key});

  final LevelController levelController;

  static const _names = {
    ServiceType.feeding: 'Dapur',
    ServiceType.cleaning: 'Salon',
    ServiceType.playing: 'Ruang Bermain',
  };

  static const _icons = {
    ServiceType.feeding: Icons.restaurant_rounded,
    ServiceType.cleaning: Icons.content_cut_rounded,
    ServiceType.playing: Icons.sports_esports_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: levelController.revision,
      builder: (context, revision, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Upgrade Fasilitas'),
            backgroundColor: Colors.transparent,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Chip(
                  avatar: const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFFFA72E),
                  ),
                  label: Text(
                    '${levelController.player.totalCoins} koin',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = (constraints.maxWidth / 270).floor().clamp(
                  2,
                  4,
                );
                final compactLandscape = constraints.maxHeight < 500;
                return GridView.count(
                  padding: const EdgeInsets.all(18),
                  crossAxisCount: columns,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: compactLandscape ? 0.74 : 1.25,
                  children: ServiceType.values
                      .map((type) => _buildCard(context, type))
                      .toList(),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(BuildContext context, ServiceType type) {
    final level = levelController.facilityLevel(type);
    final cost = levelController.upgradeCost(type);
    final maxed = cost == null;
    final canUpgrade = levelController.canUpgradeFacility(type);
    final speedLabel = switch (level) {
      2 => '15% lebih cepat',
      3 => '25% lebih cepat',
      _ => 'Kecepatan normal',
    };
    final nextSpeedLabel = switch (level) {
      1 => 'Berikutnya: 15% lebih cepat',
      2 => 'Berikutnya: 25% lebih cepat',
      _ => 'Kecepatan maksimum',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppTheme.mint,
              child: Icon(_icons[type], color: Colors.white, size: 29),
            ),
            const SizedBox(height: 8),
            Text(_names[type]!, style: Theme.of(context).textTheme.titleLarge),
            Text('Level $level/3 • $speedLabel'),
            Text(
              nextSpeedLabel,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: canUpgrade
                  ? () => levelController.upgradeFacility(type)
                  : null,
              icon: Icon(maxed ? Icons.check_rounded : Icons.upgrade_rounded),
              label: Text(maxed ? 'Maksimal' : 'Upgrade • $cost koin'),
            ),
          ],
        ),
      ),
    );
  }
}
