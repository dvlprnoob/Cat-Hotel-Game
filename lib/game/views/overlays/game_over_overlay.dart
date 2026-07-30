import 'package:flutter/material.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({
    required this.earnedCoins,
    required this.targetCoins,
    required this.onRestart,
    required this.onExit,
    super.key,
  });

  final int earnedCoins;
  final int targetCoins;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final missingCoins = (targetCoins - earnedCoins).clamp(0, targetCoins);
    return ColoredBox(
      color: const Color(0xAA2A1713),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(30, 22, 30, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.sentiment_dissatisfied_rounded,
                    size: 52,
                    color: Color(0xFFFF7E67),
                  ),
                  Text(
                    'Hampir Berhasil!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kamu mengumpulkan $earnedCoins koin. '
                    'Tinggal $missingCoins koin lagi untuk mencapai target!',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onRestart,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Coba Lagi'),
                      ),
                      TextButton.icon(
                        onPressed: onExit,
                        icon: const Icon(Icons.home_rounded),
                        label: const Text('Menu'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
