import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

/// Thin line that fades out at both ends.
class SoftDivider extends StatelessWidget {
  const SoftDivider({
    super.key,
    this.maxWidth = 360,
    this.color = AppColors.maroon,
    this.padding = 4,
  });

  final double maxWidth;
  final Color color;
  final double padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: padding),
    child: Center(
      heightFactor: 1,
      child: Container(
        height: 1,
        constraints: BoxConstraints(maxWidth: maxWidth),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0),
              color.withValues(alpha: 0.4),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    ),
  );
}

/// White pill button used at the top of the music and responses pages.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.leading,
    required this.text,
    required this.onTap,
  });

  final Widget leading;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    label: text,
    pressedScale: 0.95,
    radius: 999,
    child: Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 4),
              blurRadius: 6,
              spreadRadius: -1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leading,
            const SizedBox(width: 8),
            Text(
              text,
              style: AppText.sans(
                12,
                weight: FontWeight.w500,
                color: AppColors.maroon,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Loading spinner with its caption.
class LoadingResponses extends StatelessWidget {
  const LoadingResponses({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Column(
      children: [
        const SizedBox.square(
          dimension: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppColors.maroon,
            backgroundColor: AppColors.stone300,
          ),
        ),
        const SizedBox(height: 16),
        Text('Memuatkan respons...', style: AppText.sans(14)),
      ],
    ),
  );
}

/// Coloured message box for errors and confirmations.
class MessageBox extends StatelessWidget {
  const MessageBox.error(this.text, {super.key, this.action})
    : background = AppColors.rose50,
      border = AppColors.rose200,
      color = AppColors.rose800;

  const MessageBox.success(this.text, {super.key, this.action})
    : background = AppColors.emerald50,
      border = AppColors.emerald200,
      color = AppColors.emerald800;

  final String text;
  final Widget? action;
  final Color background;
  final Color border;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppText.sans(context.responsive(15, 16), color: color),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}
