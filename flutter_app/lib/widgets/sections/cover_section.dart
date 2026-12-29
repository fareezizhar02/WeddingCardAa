import 'package:flutter/material.dart';

import '../../controllers/music_controller.dart';
import '../../data/event_details.dart';
import '../../theme/app_theme.dart';
import '../artboard.dart';
import '../motion.dart';

/// Envelope with the couple's names, the date medallion, the monogram, and the
/// vinyl that plays the music.
class CoverSection extends StatelessWidget {
  const CoverSection({super.key, required this.music});

  final MusicController music;

  @override
  Widget build(BuildContext context) {
    final date = EventDetails.countdownTarget;
    final name = AppText.script(84);
    final monogram = AppColors.ivory;

    return Artboard(
      height: 930,
      children: [
        const Art('cover_back', top: 30, depth: -0.22, limit: 110),
        const Art('cover'),
        const Art('cover_flowers', left: 20, top: 60, width: 540, depth: 0.22),
        const Art(
          'cover_butterflies',
          left: 460,
          top: 235,
          width: 110,
          depth: 0.5,
        ),
        Label(EventDetails.eventType, 293, 341, AppText.serif(20, height: 1.1)),
        Label(EventDetails.groomShort, 293, 421, name, width: 210),
        Label('&', 293, 502, AppText.script(66)),
        Label(EventDetails.brideShort, 293, 587, name, width: 210),
        Label(
          '${date.day}',
          131,
          597,
          AppText.serif(29, color: AppColors.ivory),
        ),
        Label(
          EventDetails.monthName,
          131,
          648,
          AppText.script(58, color: AppColors.ivory),
          width: 150,
        ),
        Label(
          '${date.year}',
          131,
          703,
          AppText.serif(29, color: AppColors.ivory),
        ),
        Label(
          EventDetails.initials.$1,
          426,
          688,
          AppText.serif(112, color: monogram, height: 1),
        ),
        Label(
          EventDetails.initials.$2,
          472,
          730,
          AppText.script(118, color: monogram, height: 1),
        ),
        At(
          268,
          792,
          width: 110,
          child: ListenableBuilder(
            listenable: music,
            builder: (context, _) => Tappable(
              onTap: music.togglePlay,
              label: music.isPlaying ? 'Hentikan muzik' : 'Mainkan muzik',
              hoverScale: 1.05,
              radius: 12,
              child: Column(
                children: [
                  _SpinningVinyl(spinning: music.isPlaying),
                  const SizedBox(height: 2),
                  Text(
                    music.isPlaying ? 'Pause Music' : 'Play Music',
                    style: AppText.serif(20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpinningVinyl extends StatefulWidget {
  const _SpinningVinyl({required this.spinning});

  final bool spinning;

  @override
  State<_SpinningVinyl> createState() => _SpinningVinylState();
}

class _SpinningVinylState extends State<_SpinningVinyl>
    with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.spinning) _spin.repeat();
  }

  @override
  void didUpdateWidget(_SpinningVinyl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spinning == oldWidget.spinning) return;
    widget.spinning ? _spin.repeat() : _spin.stop();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _spin,
    child: Image.asset('assets/art/vinyl.webp', width: 62, height: 62),
  );
}
