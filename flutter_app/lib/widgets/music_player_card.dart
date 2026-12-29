import 'package:flutter/material.dart';

import '../controllers/music_controller.dart';
import '../data/event_details.dart';
import '../theme/app_theme.dart';
import 'artboard.dart';
import 'common.dart';
import 'motion.dart';

/// "Lagu Kami": a vinyl player that controls the background music.
class MusicPlayerCard extends StatelessWidget {
  const MusicPlayerCard({super.key, required this.music});

  final MusicController music;

  @override
  Widget build(BuildContext context) {
    final caption = AppText.sans(11, tracking: 0.1, color: AppColors.ink);

    return Container(
      constraints: const BoxConstraints(maxWidth: 672),
      padding: EdgeInsets.all(context.isMd ? 48 : context.responsive(28, 40)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.maroon, width: 1.5),
        color: const Color(0xFFFDFBF7),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(0, 10),
            blurRadius: 40,
          ),
        ],
      ),
      child: ListenableBuilder(
        listenable: music,
        builder: (context, _) => Column(
          children: [
            Text('LAGU', style: caption),
            const SizedBox(height: 8),
            Text(
              'Lagu Kami',
              style: AppText.script(context.responsive(42, 52)),
            ),
            const SizedBox(height: 8),
            Text(
              'Sebuah melodi yang dekat di hati',
              textAlign: TextAlign.center,
              style: AppText.sans(
                context.responsive(11, 12),
                tracking: 0.025,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            const SoftDivider(maxWidth: 280),
            SizedBox(height: context.responsive(16, 28)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: _Vinyl(
                isPlaying: music.isPlaying,
                size: context.isMd ? 384 : context.responsive(264, 320),
              ),
            ),
            SizedBox(height: context.responsive(16, 28)),
            Text(
              EventDetails.musicAsset == null
                  ? 'LAGU PILIHAN'
                  : 'SEDANG DIMAINKAN',
              style: caption,
            ),
            const SizedBox(height: 6),
            Text(
              EventDetails.songTitle,
              textAlign: TextAlign.center,
              style: AppText.serif(context.responsive(16, 18)),
            ),
            const SizedBox(height: 6),
            Text(
              EventDetails.songArtist,
              textAlign: TextAlign.center,
              style: AppText.sans(11, tracking: 0.025, color: AppColors.ink),
            ),
            SizedBox(height: context.responsive(16, 28)),
            if (EventDetails.musicAsset != null) ...[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: _Progress(music),
              ),
              SizedBox(height: context.responsive(16, 28)),
            ],
            _playButton(context),
            if (EventDetails.musicAsset == null) ...[
              const SizedBox(height: 8),
              Text('Dengar di YouTube', style: AppText.serif(15)),
            ],
            SizedBox(height: context.responsive(16, 28)),
            Text(
              'Semoga lagu ini menambah seri hari bahagia 🌿',
              textAlign: TextAlign.center,
              style: AppText.sans(11, tracking: 0.025, color: AppColors.ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _playButton(BuildContext context) => Tappable(
    onTap: music.togglePlay,
    label: music.isPlaying ? 'Jeda' : 'Main',
    hoverScale: 1.03,
    radius: 999,
    child: Container(
      width: context.responsive(56, 64),
      height: context.responsive(56, 64),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.maroon,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(0, 2),
            blurRadius: 5,
          ),
        ],
      ),
      child: Icon(
        music.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
        size: 32,
        color: AppColors.ivory,
      ),
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress(this.music);

  final MusicController music;

  static String _format(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final style = AppText.sans(11, tracking: 0.025, color: AppColors.ink);
    return StreamBuilder(
      stream: music.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? music.position;
        final total = music.duration;
        final progress = total > Duration.zero
            ? (position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
            : 0.0;
        return Column(
          spacing: 8,
          children: [
            Container(
              width: double.infinity,
              height: 6,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.stone200.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(999),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.maroonDark, AppColors.maroon],
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_format(position), style: style),
                Text(_format(total), style: style),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Vinyl extends StatefulWidget {
  const _Vinyl({required this.isPlaying, required this.size});

  final bool isPlaying;
  final double size;

  @override
  State<_Vinyl> createState() => _VinylState();
}

class _VinylState extends State<_Vinyl> with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isPlaying) _spin.repeat();
  }

  @override
  void didUpdateWidget(_Vinyl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying == oldWidget.isPlaying) return;
    widget.isPlaying ? _spin.repeat() : _spin.stop();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    const photo = EventDetails.songImage;
    final disc = size * 0.8;
    final label = size * 0.66;

    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.stone800, AppColors.stone900, Colors.black],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x59000000),
            offset: Offset(0, 20),
            blurRadius: 60,
            spreadRadius: -10,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _spin,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: disc,
                  height: disc,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.stone700,
                        AppColors.stone800,
                        AppColors.stone900,
                      ],
                    ),
                  ),
                ),
                Container(
                  width: label,
                  height: label,
                  alignment: const Alignment(0, -0.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.maroon, AppColors.maroonDark],
                    ),
                  ),
                  child: photo == null
                      ? CoupleNames(size * 0.12, color: AppColors.ivory)
                      : ClipOval(
                          child: Image.asset(
                            photo,
                            width: label,
                            height: label,
                            fit: BoxFit.cover,
                            semanticLabel: 'Gambar ${EventDetails.coupleShort}',
                          ),
                        ),
                ),
              ],
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.stone200.withValues(alpha: 0.9),
              border: Border.all(color: AppColors.stone300),
            ),
          ),
          Positioned(
            top: 32,
            right: 40,
            child: AnimatedRotation(
              // The tonearm, resting at -6 degrees and playing at -22.
              turns: (widget.isPlaying ? -22 : -6) / 360,
              alignment: Alignment.topCenter,
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOut,
              child: SizedBox(
                width: 12,
                height: 132,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      width: 8,
                      height: 128,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.stone300, AppColors.stone500],
                        ),
                      ),
                    ),
                    const Align(
                      alignment: Alignment.bottomCenter,
                      child: CircleAvatar(
                        radius: 6,
                        backgroundColor: AppColors.stone700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
