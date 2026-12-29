import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fades (and optionally slides or scales) its child in once, after [delay].
class FadeIn extends StatefulWidget {
  const FadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.offset = Offset.zero,
    this.scale = 1,
    this.curve = AppCurves.elegant,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Starting offset in logical pixels.
  final Offset offset;

  /// Starting scale.
  final double scale;
  final Curve curve;

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, _controller.forward);
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Entrance(
    animation: _controller,
    curve: widget.curve,
    offset: widget.offset,
    scale: widget.scale,
    child: widget.child,
  );
}

/// Applies fade, slide and scale from [animation].
class Entrance extends StatelessWidget {
  const Entrance({
    super.key,
    required this.animation,
    required this.child,
    this.curve = AppCurves.elegant,
    this.offset = Offset.zero,
    this.scale = 1,
  });

  final Animation<double> animation;
  final Curve curve;
  final Offset offset;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = curve.transform(animation.value);
      return Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: offset * (1 - t),
          child: Transform.scale(scale: scale + (1 - scale) * t, child: child),
        ),
      );
    },
  );
}

/// Plays an entrance the first time its child scrolls into view.
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 800),
    this.offset = Offset.zero,
    this.scale = 1,
    this.margin = 80,
  });

  const RevealOnScroll.fadeUp({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  }) : duration = const Duration(milliseconds: 800),
       offset = const Offset(0, 50),
       scale = 1,
       margin = 80;

  const RevealOnScroll.scale({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  }) : duration = const Duration(milliseconds: 800),
       offset = Offset.zero,
       scale = 0.92,
       margin = 80;

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double scale;

  /// How far inside the viewport the child must be before it plays.
  final double margin;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  ScrollPosition? _position;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reading the size here re-checks visibility when the window resizes.
    MediaQuery.sizeOf(context);
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    if (_timer != null) return;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted || _timer != null) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final viewport = MediaQuery.sizeOf(context).height;
    final visible =
        top < viewport - widget.margin && top + box.size.height > widget.margin;
    if (!visible) return;
    _position?.removeListener(_check);
    _timer = Timer(widget.delay, _controller.forward);
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Entrance(
    animation: _controller,
    offset: widget.offset,
    scale: widget.scale,
    child: widget.child,
  );
}

/// Loops an animation from 0 to 1 and rebuilds [builder] with its value.
class Looping extends StatefulWidget {
  const Looping({
    super.key,
    required this.duration,
    required this.builder,
    this.child,
    this.reverse = false,
  });

  final Duration duration;
  final bool reverse;
  final ValueWidgetBuilder<double> builder;
  final Widget? child;

  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: widget.reverse);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _controller,
    builder: widget.builder,
    child: widget.child,
  );
}

/// Accessible button that grows slightly on hover and shrinks when pressed.
class Tappable extends StatefulWidget {
  const Tappable({
    super.key,
    required this.onTap,
    required this.label,
    required this.child,
    this.pressedScale = 0.97,
    this.hoverScale = 1,
    this.radius = 16,
  });

  /// Null disables the button.
  final VoidCallback? onTap;
  final String label;
  final Widget child;
  final double pressedScale;
  final double hoverScale;

  /// Corner radius of the keyboard focus ring.
  final double radius;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final scale = !enabled
        ? 1.0
        : _pressed
        ? widget.pressedScale
        : _hovered
        ? widget.hoverScale
        : 1.0;

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap?.call(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                border: _focused
                    ? Border.all(color: AppColors.focusRing, width: 2)
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
