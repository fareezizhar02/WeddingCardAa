import 'package:flutter/material.dart';

import '../controllers/auto_scroll_engine.dart';
import '../theme/app_theme.dart';
import 'bottom_nav.dart';
import 'motion.dart';

/// "Auto-scroll •••" while the tour runs, and the button to resume it.
class AutoScrollOverlay extends StatelessWidget {
  const AutoScrollOverlay({super.key, required this.engine});

  final AutoScrollEngine engine;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: engine,
    builder: (context, _) {
      final running = engine.state == AutoScrollState.running;
      return Padding(
        padding: EdgeInsets.only(bottom: BottomNav.heightOf(context) + 20),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: engine.showResumeChip
              ? _ResumeChip(onTap: engine.resumeFromDoa)
              : running
              ? const IgnorePointer(child: _RunningPill())
              : const SizedBox.shrink(),
        ),
      );
    },
  );
}

class _RunningPill extends StatelessWidget {
  const _RunningPill();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(999),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A000000),
          offset: Offset(0, 10),
          blurRadius: 25,
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(
          'AUTO-SCROLL',
          style: AppText.sans(11, tracking: 0.1, color: AppColors.maroon),
        ),
        Looping(
          duration: const Duration(milliseconds: 600),
          reverse: true,
          builder: (context, t, child) => Opacity(
            opacity: 0.35 + 0.65 * Curves.easeInOut.transform(t),
            child: child,
          ),
          child: Text(
            '•••',
            style: AppText.sans(11, height: 1, color: AppColors.maroon),
          ),
        ),
      ],
    ),
  );
}

class _ResumeChip extends StatelessWidget {
  const _ResumeChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    label: 'Sambung auto-scroll',
    pressedScale: 0.98,
    hoverScale: 1.02,
    radius: 999,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.maroon.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, 14),
            blurRadius: 35,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Icon(Icons.play_arrow_rounded, size: 16, color: Colors.white),
          Text(
            'SAMBUNG AUTO-SCROLL',
            style: AppText.sans(11, tracking: 0.1, color: Colors.white),
          ),
        ],
      ),
    ),
  );
}
