import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

enum NavItem {
  contact('Hubungi', LucideIcons.phone),
  music('Muzik', LucideIcons.music),
  rsvp('RSVP', LucideIcons.mail),
  calendar('Kalendar', LucideIcons.calendar),
  location('Lokasi', LucideIcons.mapPin);

  const NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Fixed bottom bar with five actions and a prominent RSVP in the centre.
class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.active, required this.onSelected});

  /// Highlighted item, if any.
  final NavItem? active;
  final ValueChanged<NavItem> onSelected;

  static double heightOf(BuildContext context) =>
      (context.isSideways ? 58.0 : context.responsive(64.0, 80.0)) +
      MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) => Container(
    height: heightOf(context),
    padding: EdgeInsets.only(
      left: 8,
      right: 8,
      bottom: MediaQuery.paddingOf(context).bottom,
    ),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.maroon, AppColors.maroonDark],
      ),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33390812),
          offset: Offset(0, -4),
          blurRadius: 20,
        ),
      ],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final item in NavItem.values)
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: FadeIn(
                delay: Duration(milliseconds: 500 + 80 * item.index),
                offset: const Offset(0, 20),
                child: Tappable(
                  onTap: () => onSelected(item),
                  label: item.label,
                  pressedScale: 0.95,
                  hoverScale: 1.05,
                  child: item == NavItem.rsvp
                      ? const _RsvpItem()
                      : _Item(item, isActive: item == active),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item(this.item, {required this.isActive});

  final NavItem item;
  final bool isActive;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    decoration: BoxDecoration(
      color: AppColors.ivory.withValues(alpha: isActive ? 0.16 : 0),
      borderRadius: BorderRadius.circular(12),
    ),
    child: _NavLabel(
      icon: item.icon,
      iconSize: context.responsive(20, 24),
      iconColor: AppColors.ivory,
      text: item.label,
      style: AppText.sans(
        context.responsive(10, 12),
        weight: FontWeight.w500,
        tracking: 0.025,
        color: AppColors.ivory,
      ),
    ),
  );
}

class _RsvpItem extends StatelessWidget {
  const _RsvpItem();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.paper, Color(0xFFE6D3C2)],
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          offset: const Offset(0, 6),
          blurRadius: 12,
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned.fill(
          child: Looping(
            duration: const Duration(seconds: 1),
            reverse: true,
            builder: (context, value, _) {
              final t = Curves.easeInOut.transform(value);
              return Transform.scale(
                scale: 1 + 0.05 * t,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white.withValues(alpha: 0.4 * t),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: context.responsive(6, 8),
          ),
          child: Center(
            heightFactor: 1,
            child: _NavLabel(
              icon: NavItem.rsvp.icon,
              iconSize: context.responsive(22, 26),
              iconColor: AppColors.maroon,
              text: NavItem.rsvp.label,
              style: AppText.sans(
                context.responsive(11, 13),
                weight: FontWeight.w600,
                tracking: 0.025,
                height: 1.33,
                color: AppColors.maroon,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _NavLabel extends StatelessWidget {
  const _NavLabel({
    required this.icon,
    required this.iconSize,
    required this.iconColor,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final double iconSize;
  final Color iconColor;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Icon(icon, size: iconSize, color: iconColor),
      // Labels keep their size so that the bar never overflows.
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text.toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: style,
        ),
      ),
    ],
  );
}
