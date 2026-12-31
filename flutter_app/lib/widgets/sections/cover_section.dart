import 'package:flutter/material.dart';

import '../../data/event_details.dart';
import '../../theme/app_theme.dart';
import '../alive.dart';
import '../artboard.dart';

/// Envelope with the couple's names, the date medallion and the monogram.
class CoverSection extends StatelessWidget {
  const CoverSection({super.key});

  @override
  Widget build(BuildContext context) {
    final date = EventDetails.countdownTarget;
    final name = AppText.script(84);
    final monogram = AppColors.ivory;

    return Artboard(
      height: 930,
      children: [
        const Art('cover_back', top: 30, depth: -0.35, limit: 200),
        const Art('cover'),
        const Art('cover_flowers', left: 20, top: 60, width: 540, depth: 0.45),
        const Art(
          'cover_butterflies',
          left: 460,
          top: 235,
          width: 110,
          depth: 0.9,
          child: Butterflies.pair(wander: 14),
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
      ],
    );
  }
}
