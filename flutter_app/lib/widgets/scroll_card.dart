import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

/// Titled card whose content scrolls inside a limited height, used for the doa
/// and the wishes. At either end, scrolling carries on to the page behind it.
class ScrollCard extends StatefulWidget {
  const ScrollCard({
    super.key,
    required this.title,
    required this.maxHeight,
    required this.child,
    this.cue,
    this.onLeave,
  });

  final String title;
  final double maxHeight;

  /// Hint shown while the content is scrollable and still at the top.
  final String? cue;

  /// Called when the guest swipes past the end (1) or the start (-1), having
  /// started there. Replaces scrolling the page along.
  final ValueChanged<int>? onLeave;
  final Widget child;

  @override
  State<ScrollCard> createState() => _ScrollCardState();
}

class _ScrollCardState extends State<ScrollCard> {
  final _controller = ScrollController();
  bool _showCue = false;

  /// For [ScrollCard.onLeave]: where the swipe may leave, and how far it went.
  bool _fromStart = false;
  bool _fromEnd = false;
  double _beyond = 0;

  static const _leaveDistance = 48.0;

  void _onSwipe(ScrollNotification notification, ValueChanged<int> onLeave) {
    if (notification is ScrollStartNotification) {
      _fromStart = notification.metrics.extentBefore < 1;
      _fromEnd = notification.metrics.extentAfter < 1;
      _beyond = 0;
    } else if (notification is OverscrollNotification &&
        notification.dragDetails != null) {
      _beyond += notification.overscroll;
      final direction = _fromEnd && _beyond > _leaveDistance
          ? 1
          : _fromStart && _beyond < -_leaveDistance
          ? -1
          : 0;
      if (direction == 0) return;
      // Once per swipe.
      _fromStart = _fromEnd = false;
      onLeave(direction);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetrics metrics) {
    final show = metrics.maxScrollExtent > 8 && metrics.pixels < 6;
    if (show != _showCue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _showCue = show);
      });
    }
    return false;
  }

  bool _onScroll(ScrollNotification notification) {
    if (widget.onLeave case final onLeave?) {
      _onSwipe(notification, onLeave);
    } else if (notification is OverscrollNotification) {
      final page = Scrollable.maybeOf(context)?.position;
      if (page != null) {
        final target = (page.pixels + notification.overscroll).clamp(
          page.minScrollExtent,
          page.maxScrollExtent,
        );
        if (target != page.pixels) page.jumpTo(target);
      }
    }
    return _onMetrics(notification.metrics);
  }

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.maroon, width: 1.5),
    ),
    child: Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(color: AppColors.maroon),
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: AppText.script(42, color: AppColors.ivory, height: 1.1),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: widget.maxHeight),
          child: Stack(
            children: [
              _scrollArea(context),
              const _EdgeFade(top: true),
              const _EdgeFade(top: false),
              if (widget.cue != null && _showCue)
                Positioned(
                  top: 8,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(child: _ScrollCue(widget.cue!)),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _scrollArea(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(
      scrollbars: false,
      overscroll: false,
      physics: const ClampingScrollPhysics(),
    ),
    child: RawScrollbar(
      controller: _controller,
      thumbColor: const Color(0x665A1020),
      thickness: 5,
      radius: const Radius.circular(999),
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _onMetrics(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: SingleChildScrollView(
            controller: _controller,
            primary: false,
            padding: EdgeInsets.all(
              context.responsive(20, 24),
              // Room for the hint, so that it never covers the first line.
            ).copyWith(top: widget.cue == null ? null : 48),
            child: SizedBox(width: double.infinity, child: widget.child),
          ),
        ),
      ),
    ),
  );
}

class _EdgeFade extends StatelessWidget {
  const _EdgeFade({required this.top});

  final bool top;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    top: top ? 0 : null,
    bottom: top ? null : 0,
    height: top ? 24 : 28,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: top ? Alignment.topCenter : Alignment.bottomCenter,
            end: top ? Alignment.bottomCenter : Alignment.topCenter,
            colors: const [Color(0xE6FDFBF7), Color(0x00FDFBF7)],
          ),
        ),
      ),
    ),
  );
}

class _ScrollCue extends StatelessWidget {
  const _ScrollCue(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FadeIn(
    offset: const Offset(0, -4),
    duration: const Duration(milliseconds: 350),
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              offset: Offset(0, 10),
              blurRadius: 25,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text.toUpperCase(),
              style: AppText.sans(10, tracking: 0.1, color: AppColors.maroon),
            ),
            const SizedBox(width: 8),
            Looping(
              duration: const Duration(milliseconds: 600),
              reverse: true,
              builder: (context, t, child) => Transform.translate(
                offset: Offset(0, 3 * Curves.easeInOut.transform(t)),
                child: child,
              ),
              child: const Icon(
                Icons.arrow_downward,
                size: 12,
                color: AppColors.maroon,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
