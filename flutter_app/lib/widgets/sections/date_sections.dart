import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/event_details.dart';
import '../../theme/app_theme.dart';
import '../artboard.dart';
import '../motion.dart';

/// "Counting Days": live countdown in an ornate frame. Stays at zero after the
/// wedding.
class CountdownSection extends StatefulWidget {
  const CountdownSection({super.key});

  @override
  State<CountdownSection> createState() => _CountdownSectionState();
}

class _CountdownSectionState extends State<CountdownSection> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final difference = EventDetails.countdownTarget.difference(DateTime.now());
    final left = difference.isNegative ? Duration.zero : difference;
    final units = [
      (151.0, '${left.inDays}', 'DAYS'),
      (261.0, '${left.inHours % 24}', 'HOURS'),
      (356.0, '${left.inMinutes % 60}', 'MINUTES'),
      (452.0, '${left.inSeconds % 60}', 'SECONDS'),
    ];

    return Artboard(
      height: 530,
      children: [
        Label('Counting', 232, 52, AppText.script(100)),
        Label('Days', 398, 116, AppText.serif(66, height: 1)),
        const Art('frame', left: 40, top: 155, width: 510),
        const Art(
          'frame_flower',
          left: 450,
          top: 235,
          width: 70,
          depth: 0.12,
          limit: 7,
        ),
        for (final (x, value, label) in units) ...[
          Label(value.padLeft(2, '0'), x, 312, AppText.digits(54), width: 90),
          Label(label, x, 361, AppText.digits(17)),
        ],
        for (final x in const [207.0, 309.0, 404.0])
          Label(':', x, 310, AppText.digits(44)),
      ],
    );
  }
}

/// The wedding month. Tapping the heart saves the date.
class CalendarSection extends StatelessWidget {
  const CalendarSection({super.key, required this.onSaveDate});

  final VoidCallback onSaveDate;

  static const _weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _firstRow = 162.0, _rowHeight = 66.5;

  static double _x(int column) => 73 + 73.8 * column;

  @override
  Widget build(BuildContext context) {
    final date = EventDetails.countdownTarget;
    // DateTime counts Monday as 1; this calendar starts on Sunday.
    final lead = DateTime(date.year, date.month).weekday % 7;
    final days = DateTime(date.year, date.month + 1, 0).day;
    final rows = (lead + days + 6) ~/ 7;
    final style = AppText.sans(
      19,
      weight: FontWeight.w700,
      color: AppColors.maroon,
    );

    return Artboard(
      height: _firstRow + rows * _rowHeight + 50,
      children: [
        Label(EventDetails.monthName, 294, 42, AppText.script(98)),
        for (final (column, name) in _weekdays.indexed)
          Label(name, _x(column), 130, style),
        for (var day = 1; day <= days; day++)
          if (day != date.day)
            Label(
              '$day',
              _x((lead + day - 1) % 7),
              _firstRow + (lead + day - 1) ~/ 7 * _rowHeight,
              style,
            ),
        At(
          _x((lead + date.day - 1) % 7),
          _firstRow + (lead + date.day - 1) ~/ 7 * _rowHeight,
          width: 60,
          child: Tappable(
            onTap: onSaveDate,
            label: 'Simpan tarikh',
            hoverScale: 1.1,
            child: Looping(
              duration: const Duration(milliseconds: 900),
              reverse: true,
              builder: (context, t, child) => Transform.scale(
                scale: 1 + 0.08 * Curves.easeInOut.transform(t),
                child: child,
              ),
              child: SizedBox.square(
                dimension: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.favorite,
                      size: 44,
                      color: AppColors.maroon,
                    ),
                    Text(
                      '${date.day}',
                      style: style.copyWith(color: AppColors.ivory),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Label(
          'Tekan hati untuk simpan tarikh',
          294,
          _firstRow + rows * _rowHeight,
          AppText.serif(22),
        ),
      ],
    );
  }
}
