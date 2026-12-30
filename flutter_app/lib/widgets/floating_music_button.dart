import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../controllers/music_controller.dart';
import '../theme/app_theme.dart';
import 'bottom_nav.dart';
import 'motion.dart';

/// Speaker button above the bottom bar that silences the music.
///
/// It pauses the song rather than muting it, because iPhone browsers ignore
/// volume changes made by a page.
class FloatingMusicButton extends StatelessWidget {
  const FloatingMusicButton({super.key, required this.music});

  final MusicController music;

  @override
  Widget build(BuildContext context) {
    final size = context.isTiny ? 44.0 : context.responsive(48.0, 56.0);
    return Padding(
      padding: EdgeInsets.only(
        right: context.responsive(12, 24),
        bottom: BottomNav.heightOf(context) + (context.isTiny ? 10 : 16),
      ),
      child: FadeIn(
        delay: const Duration(milliseconds: 500),
        scale: 0,
        child: ListenableBuilder(
          listenable: music,
          builder: (context, _) => Tappable(
            onTap: music.togglePlay,
            label: music.isPlaying ? 'Senyapkan muzik' : 'Bunyikan muzik',
            pressedScale: 0.9,
            hoverScale: 1.1,
            radius: 999,
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  if (music.isPlaying) const _Pulse(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.paper,
                      border: Border.all(
                        color: AppColors.maroon.withValues(alpha: 0.3),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33390812),
                          offset: Offset(0, 6),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Icon(
                      music.isPlaying
                          ? LucideIcons.volume2
                          : LucideIcons.volumeX,
                      size: size * 0.45,
                      color: AppColors.maroon,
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
}

/// Ring that spreads from the button while the music plays.
class _Pulse extends StatelessWidget {
  const _Pulse();

  @override
  Widget build(BuildContext context) => Looping(
    duration: const Duration(seconds: 2),
    builder: (context, value, _) {
      final t = Curves.easeOut.transform(value);
      return Transform.scale(
        scale: 1 + 0.5 * t,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.maroon.withValues(alpha: 0.5 * (1 - t)),
              width: 2,
            ),
          ),
        ),
      );
    },
  );
}
