import 'package:flutter/material.dart';

import '../../controllers/game_hud_controller.dart';

class GameHud extends StatelessWidget {
  const GameHud({required this.controller, required this.onPause, super.key});

  final GameHudController controller;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Align(
          alignment: Alignment.topCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xEE4A342E),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 7, 14, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ValueListenableBuilder<int>(
                        valueListenable: controller.remainingSeconds,
                        builder: (context, seconds, _) =>
                            _PulsingTimer(seconds: seconds),
                      ),
                      _divider,
                      ValueListenableBuilder<int>(
                        valueListenable: controller.coins,
                        builder: (context, coins, _) {
                          return ValueListenableBuilder<int>(
                            valueListenable: controller.targetCoins,
                            builder: (context, target, _) => _HudValue(
                              icon: Icons.monetization_on_rounded,
                              text: '$coins/$target',
                              color: const Color(0xFFFFD166),
                            ),
                          );
                        },
                      ),
                      _divider,
                      ValueListenableBuilder<int>(
                        valueListenable: controller.servedCats,
                        builder: (context, served, _) => _HudValue(
                          icon: Icons.pets_rounded,
                          text: '$served',
                          color: const Color(0xFF8EE3C7),
                        ),
                      ),
                      _divider,
                      ValueListenableBuilder<int>(
                        valueListenable: controller.combo,
                        builder: (context, combo, _) => _HudValue(
                          icon: Icons.local_fire_department_rounded,
                          text: 'x$combo',
                          color: const Color(0xFFFFA76C),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: onPause,
                        tooltip: 'Jeda',
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7E67),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(38, 38),
                        ),
                        icon: const Icon(Icons.pause_rounded),
                      ),
                    ],
                  ),
                  ValueListenableBuilder<double>(
                    valueListenable: controller.levelProgress,
                    builder: (context, progress, _) => SizedBox(
                      width: 350,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor: const Color(0x44FFFFFF),
                        color: const Color(0xFF8EE3C7),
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
  }

  static const _divider = Padding(
    padding: EdgeInsets.symmetric(horizontal: 10),
    child: SizedBox(
      height: 24,
      child: VerticalDivider(color: Color(0x55FFFFFF), width: 1),
    ),
  );
}

class _PulsingTimer extends StatelessWidget {
  const _PulsingTimer({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final safeSeconds = seconds.clamp(0, 5999);
    final warning = safeSeconds <= 10;
    final minutes = safeSeconds ~/ 60;
    final remaining = safeSeconds % 60;
    final label =
        '${minutes.toString().padLeft(2, '0')}:'
        '${remaining.toString().padLeft(2, '0')}';

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 350),
      tween: Tween(begin: 1, end: warning && safeSeconds.isEven ? 1.12 : 1),
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: _HudValue(
        icon: Icons.timer_rounded,
        text: label,
        color: warning ? const Color(0xFFFF7E67) : Colors.white,
      ),
    );
  }
}

class _HudValue extends StatelessWidget {
  const _HudValue({
    required this.icon,
    required this.text,
    this.color = Colors.white,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
