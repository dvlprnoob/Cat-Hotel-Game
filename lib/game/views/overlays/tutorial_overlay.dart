import 'package:flutter/material.dart';

class TutorialOverlay extends StatefulWidget {
  const TutorialOverlay({required this.onCompleted, super.key});

  final VoidCallback onCompleted;

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay> {
  static const _steps = [
    (
      icon: Icons.touch_app_rounded,
      title: 'Pilih kucing',
      description: 'Tekan salah satu kucing yang sedang menunggu.',
    ),
    (
      icon: Icons.chat_bubble_rounded,
      title: 'Lihat permintaannya',
      description: 'Bubble di atas kucing menunjukkan layanan yang dibutuhkan.',
    ),
    (
      icon: Icons.room_service_rounded,
      title: 'Pilih fasilitas',
      description: 'Tekan fasilitas FOOD, CLEAN, atau PLAY yang sesuai.',
    ),
    (
      icon: Icons.favorite_rounded,
      title: 'Jaga kesabaran',
      description: 'Layani kucing sebelum patience bar-nya habis.',
    ),
    (
      icon: Icons.emoji_events_rounded,
      title: 'Capai target',
      description: 'Kumpulkan target koin sebelum waktu level habis.',
    ),
  ];

  int _currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];
    final isLast = _currentStep == _steps.length - 1;
    return ColoredBox(
      color: const Color(0xAA2A1713),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Card(
              elevation: 20,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Cara Bermain',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: widget.onCompleted,
                          child: const Text('Lewati'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Icon(step.icon, size: 54, color: const Color(0xFFFF7E67)),
                    const SizedBox(height: 8),
                    Text(
                      step.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      step.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        for (var index = 0; index < _steps.length; index++)
                          Expanded(
                            child: Container(
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: index <= _currentStep
                                    ? const Color(0xFFFF7E67)
                                    : const Color(0xFFE2D7CA),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        const SizedBox(width: 18),
                        FilledButton(
                          onPressed: isLast
                              ? widget.onCompleted
                              : () => setState(() => _currentStep += 1),
                          child: Text(isLast ? 'Mulai!' : 'Lanjut'),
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
