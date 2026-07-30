import 'package:flutter/material.dart';

class LevelCompleteOverlay extends StatefulWidget {
  const LevelCompleteOverlay({
    required this.earnedCoins,
    required this.targetCoins,
    required this.servedCats,
    required this.angryCats,
    required this.highestCombo,
    required this.stars,
    required this.onNextLevel,
    required this.onRestart,
    required this.onExit,
    super.key,
  });

  final int earnedCoins;
  final int targetCoins;
  final int servedCats;
  final int angryCats;
  final int highestCombo;
  final int stars;
  final VoidCallback? onNextLevel;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  State<LevelCompleteOverlay> createState() => _LevelCompleteOverlayState();
}

class _LevelCompleteOverlayState extends State<LevelCompleteOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xB329594B),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 16, 28, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Level Selesai!',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final animation = CurvedAnimation(
                          parent: _controller,
                          curve: Interval(
                            index * 0.22,
                            0.5 + index * 0.22,
                            curve: Curves.elasticOut,
                          ),
                        );
                        return ScaleTransition(
                          scale: animation,
                          child: Icon(
                            index < widget.stars
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 46,
                            color: index < widget.stars
                                ? const Color(0xFFFFC857)
                                : const Color(0xFFB8AEA5),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 18,
                      runSpacing: 8,
                      children: [
                        _ResultValue(
                          label: 'Koin',
                          value: '${widget.earnedCoins}/${widget.targetCoins}',
                        ),
                        _ResultValue(
                          label: 'Terlayani',
                          value: '${widget.servedCats}',
                        ),
                        _ResultValue(
                          label: 'Marah',
                          value: '${widget.angryCats}',
                        ),
                        _ResultValue(
                          label: 'Combo terbaik',
                          value: 'x${widget.highestCombo}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 9,
                      children: [
                        if (widget.onNextLevel != null)
                          FilledButton.icon(
                            onPressed: widget.onNextLevel,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Level Berikutnya'),
                          ),
                        OutlinedButton.icon(
                          onPressed: widget.onRestart,
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Ulangi'),
                        ),
                        TextButton.icon(
                          onPressed: widget.onExit,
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
      ),
    );
  }
}

class _ResultValue extends StatelessWidget {
  const _ResultValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5DE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        child: Text(
          '$label: $value',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
