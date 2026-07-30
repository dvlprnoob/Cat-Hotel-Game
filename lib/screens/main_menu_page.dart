import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../game/controllers/level_controller.dart';

class MainMenuPage extends StatelessWidget {
  const MainMenuPage({required this.levelController, super.key});

  final LevelController levelController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: levelController.revision,
      builder: (context, revision, child) => Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFF5DE), Color(0xFFFFD8C5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 420;
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 32 : 64,
                    vertical: compact ? 14 : 30,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 9,
                              runSpacing: 8,
                              children: [
                                _Badge(
                                  icon: Icons.hotel_rounded,
                                  text: 'HOTEL KUCING PALING SIBUK',
                                  color: AppTheme.mint,
                                ),
                                _Badge(
                                  icon: Icons.monetization_on_rounded,
                                  text:
                                      '${levelController.player.totalCoins} KOIN',
                                  color: const Color(0xFFFFB84D),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Cat Hotel\nRush',
                              style: Theme.of(context).textTheme.headlineLarge
                                  ?.copyWith(
                                    fontSize: compact ? 42 : 60,
                                    height: 0.9,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Layani tamu berbulu sebelum kesabaran mereka habis!',
                              style: TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 17),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.game,
                                    arguments:
                                        levelController.highestUnlockedLevel,
                                  ),
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: const Text('Main'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.levels,
                                  ),
                                  icon: const Icon(Icons.grid_view_rounded),
                                  label: const Text('Pilih Level'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.upgrades,
                                  ),
                                  icon: const Icon(Icons.upgrade_rounded),
                                  label: const Text('Upgrade'),
                                ),
                                IconButton.outlined(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.settings,
                                  ),
                                  tooltip: 'Pengaturan',
                                  icon: const Icon(Icons.settings_rounded),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Center(
                          child: Container(
                            width: compact ? 190 : 260,
                            height: compact ? 190 : 260,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.78),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 8),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 30,
                                  offset: Offset(0, 12),
                                ),
                              ],
                            ),
                            child: CustomPaint(painter: _MenuCatPainter()),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 5),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 8);
    final catPaint = Paint()..color = AppTheme.coral;
    final outline = Paint()
      ..color = AppTheme.cocoa
      ..strokeWidth = size.width * 0.025
      ..style = PaintingStyle.stroke;
    final leftEar = Path()
      ..moveTo(size.width * 0.23, size.height * 0.38)
      ..lineTo(size.width * 0.28, size.height * 0.13)
      ..lineTo(size.width * 0.45, size.height * 0.32)
      ..close();
    final rightEar = Path()
      ..moveTo(size.width * 0.55, size.height * 0.32)
      ..lineTo(size.width * 0.72, size.height * 0.13)
      ..lineTo(size.width * 0.77, size.height * 0.38)
      ..close();
    canvas
      ..drawPath(leftEar, catPaint)
      ..drawPath(rightEar, catPaint)
      ..drawPath(leftEar, outline)
      ..drawPath(rightEar, outline)
      ..drawCircle(center, size.width * 0.29, catPaint)
      ..drawCircle(center, size.width * 0.29, outline);

    final face = Paint()
      ..color = AppTheme.cocoa
      ..strokeWidth = size.width * 0.018
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(
        center + Offset(-size.width * 0.12, -size.height * 0.02),
        center + Offset(-size.width * 0.06, -size.height * 0.02),
        face,
      )
      ..drawLine(
        center + Offset(size.width * 0.06, -size.height * 0.02),
        center + Offset(size.width * 0.12, -size.height * 0.02),
        face,
      )
      ..drawArc(
        Rect.fromCenter(
          center: center + Offset(0, size.height * 0.08),
          width: size.width * 0.11,
          height: size.height * 0.08,
        ),
        0,
        3.14,
        false,
        face,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
