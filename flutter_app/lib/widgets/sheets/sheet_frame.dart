import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_theme.dart';
import '../bottom_nav.dart';
import '../motion.dart';

/// Panel that slides up from behind the bottom bar.
///
/// It stays in the tree while closed, so that the sheets which own it keep
/// their state, but its content is only built while visible.
class SheetFrame extends StatefulWidget {
  const SheetFrame({
    super.key,
    required this.isOpen,
    required this.onClose,
    required this.icon,
    required this.title,
    required this.child,
    this.eyebrow,
  });

  final bool isOpen;
  final VoidCallback onClose;
  final IconData icon;
  final String title;

  /// Small caption above the title.
  final String? eyebrow;
  final Widget child;

  @override
  State<SheetFrame> createState() => _SheetFrameState();
}

class _SheetFrameState extends State<SheetFrame>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
    reverseDuration: const Duration(milliseconds: 300),
    value: widget.isOpen ? 1 : 0,
  )..addStatusListener((_) => setState(() {}));

  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AppCurves.elegant,
    reverseCurve: AppCurves.elegant.flipped,
  );

  @override
  void didUpdateWidget(SheetFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      widget.isOpen ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isDismissed) return const SizedBox.shrink();

    // Rest on the bottom bar, or on the keyboard while it is open.
    final bottom = math.max(
      BottomNav.heightOf(context),
      MediaQuery.viewInsetsOf(context).bottom,
    );
    final top = MediaQuery.paddingOf(context).top + 16;

    return Positioned(
      left: 16,
      right: 16,
      top: top,
      bottom: bottom,
      // Clipped, so that a sliding panel never shows through the bar.
      child: ClipRect(
        child: IgnorePointer(
          ignoring: !widget.isOpen,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(_curve),
              child: FadeTransition(opacity: _curve, child: _panel(context)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    const shape = BorderRadius.vertical(top: Radius.circular(24));
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 672),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: shape,
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, -10),
              blurRadius: 40,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: shape,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Material(
              color: AppColors.paper.withValues(alpha: 0.96),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _header(context),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: context.screenHeight * 0.7,
                      ),
                      child: SingleChildScrollView(
                        primary: false,
                        child: widget.child,
                      ),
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

  Widget _header(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(24, 16, 16, 16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.maroon, AppColors.maroonDark],
      ),
      border: Border(
        bottom: BorderSide(color: AppColors.stone200.withValues(alpha: 0.7)),
      ),
    ),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ivory),
          ),
          child: Icon(widget.icon, size: 20, color: AppColors.ivory),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.eyebrow case final eyebrow?)
                Text(
                  eyebrow.toUpperCase(),
                  style: AppText.sans(
                    11,
                    tracking: 0.1,
                    color: AppColors.ivory,
                  ),
                ),
              Text(
                widget.title,
                style: AppText.serif(19, color: AppColors.ivory),
              ),
            ],
          ),
        ),
        Tappable(
          onTap: widget.onClose,
          label: 'Tutup',
          radius: 999,
          child: const Padding(
            padding: EdgeInsets.all(10),
            child: Icon(LucideIcons.x, size: 20, color: AppColors.ivory),
          ),
        ),
      ],
    ),
  );
}

/// Bordered card that shows the date or the address inside a sheet.
class SheetInfoCard extends StatelessWidget {
  const SheetInfoCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.stone200.withValues(alpha: 0.7)),
    ),
    child: Column(children: children),
  );
}

/// Large logo button, shown in pairs.
class SheetActionTile extends StatelessWidget {
  const SheetActionTile({
    super.key,
    required this.logo,
    required this.text,
    required this.onTap,
  });

  final Widget logo;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    label: text,
    pressedScale: 0.98,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.stone200.withValues(alpha: 0.7)),
      ),
      child: Column(
        spacing: 12,
        children: [
          SizedBox(height: 44, child: Center(child: logo)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: AppText.sans(
                11,
                tracking: 0.06,
                color: AppColors.stone700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
