import 'package:flutter/material.dart';

class PauseOverlay extends StatefulWidget {
  const PauseOverlay({
    required this.onResume,
    required this.onRestart,
    required this.onExit,
    required this.musicEnabled,
    required this.soundEnabled,
    required this.onMusicChanged,
    required this.onSoundChanged,
    super.key,
  });

  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;
  final bool musicEnabled;
  final bool soundEnabled;
  final ValueChanged<bool> onMusicChanged;
  final ValueChanged<bool> onSoundChanged;

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay> {
  late bool _musicEnabled = widget.musicEnabled;
  late bool _soundEnabled = widget.soundEnabled;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0x99000000),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: _OverlayCard(
              icon: Icons.pause_circle_filled_rounded,
              title: 'Game Dijeda',
              subtitle: 'Kucing-kucing akan menunggu sampai kamu kembali.',
              children: [
                FilledButton.icon(
                  onPressed: widget.onResume,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Lanjutkan'),
                ),
                OutlinedButton.icon(
                  onPressed: widget.onRestart,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Mulai Ulang'),
                ),
                TextButton.icon(
                  onPressed: widget.onExit,
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Menu Utama'),
                ),
                FilterChip(
                  selected: _musicEnabled,
                  onSelected: (value) {
                    setState(() => _musicEnabled = value);
                    widget.onMusicChanged(value);
                  },
                  avatar: const Icon(Icons.music_note_rounded, size: 18),
                  label: const Text('Musik'),
                ),
                FilterChip(
                  selected: _soundEnabled,
                  onSelected: (value) {
                    setState(() => _soundEnabled = value);
                    widget.onSoundChanged(value);
                  },
                  avatar: const Icon(Icons.volume_up_rounded, size: 18),
                  label: const Text('Suara'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OverlayCard extends StatelessWidget {
  const _OverlayCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 430),
      child: Card(
        elevation: 16,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 22, 32, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: const Color(0xFFFF7E67)),
              const SizedBox(height: 6),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(subtitle, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: children,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
