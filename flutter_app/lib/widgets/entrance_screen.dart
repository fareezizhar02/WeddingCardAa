import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'artboard.dart';
import 'motion.dart';

/// "You're invited": the closed envelope. Tapping it breaks the seal, folds the
/// flap open and slides the card out.
class EntranceScreen extends StatefulWidget {
  const EntranceScreen({
    super.key,
    required this.onOpen,
    required this.onEnter,
  });

  /// Called on the tap itself, as browsers only allow music to start then.
  final VoidCallback onOpen;

  /// Called when the envelope has opened.
  final VoidCallback onEnter;

  @override
  State<EntranceScreen> createState() => _EntranceScreenState();
}

class _EntranceScreenState extends State<EntranceScreen>
    with SingleTickerProviderStateMixin {
  static const _length = 2300;

  /// Top-left corner of the envelope pieces, which are 412 wide.
  static const _left = 88.5, _top = 176.0;

  static const _images = [
    'opening_back',
    'opening_pocket',
    'opening_flap',
    'opening_lining',
    'opening_flowers',
    'seal',
  ];

  late final _opening = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _length),
  );

  /// A slice of the opening animation, given in milliseconds.
  Animation<double> _slice(int from, int to, Curve curve) => CurvedAnimation(
    parent: _opening,
    curve: Interval(from / _length, to / _length, curve: curve),
  );

  late final _text = ReverseAnimation(_slice(0, 400, Curves.easeOut));
  late final _seal = _slice(0, 350, Curves.easeIn);
  late final _flap = _slice(250, 1050, Curves.easeInOutCubic);
  late final _card = _slice(900, 1750, Curves.easeInOutCubic);
  late final _leave = _slice(1750, _length, Curves.easeIn);

  bool _loading = false;
  bool _ready = false;
  bool _opened = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) return;
    _loading = true;
    // Shown once complete, rather than piece by piece.
    unawaited(
      Future.wait([
        for (final name in _images)
          precacheImage(AssetImage('assets/art/$name.webp'), context),
      ]).then((_) {
        if (mounted) setState(() => _ready = true);
      }),
    );
  }

  void _open() {
    if (_opened) return;
    setState(() => _opened = true);
    widget.onOpen();
    _opening.forward().whenComplete(() {
      if (mounted) widget.onEnter();
    });
  }

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: ReverseAnimation(_leave),
    child: ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.12).animate(_leave),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Artboard.width),
            child: AnimatedOpacity(
              opacity: _ready ? 1 : 0,
              alwaysIncludeSemantics: true,
              duration: const Duration(milliseconds: 600),
              child: FittedBox(
                child: Padding(
                  // The tall letters reach above the artboard.
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: SizedBox(
                    width: Artboard.width,
                    child: Artboard(height: 570, children: _layers()),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _layers() => [
    const Art('opening_back', left: _left, top: _top, width: 412),
    _flapLayer(open: true),
    _cardLayer(),
    const Art('opening_pocket', left: _left, top: _top, width: 412),
    _flapLayer(open: false),
    const Art('opening_flowers', top: 220),
    _sealLayer(),
    _fading(Label('INVITED', 294, 134, AppText.serif(76, height: 1))),
    _fading(
      Label('You’re', 292, 36, AppText.script(112, weight: FontWeight.w400)),
    ),
    _fading(
      Label('Click the envelope to open...', 294, 540, AppText.serif(30)),
    ),
    // The whole envelope is the button.
    Positioned(
      left: _left + 10,
      top: _top + 10,
      child: Tappable(
        onTap: _opened ? null : _open,
        label: 'Buka jemputan',
        child: const SizedBox(width: 392, height: 286),
      ),
    ),
  ];

  /// Fades with the opening, while keeping [child] positioned in the artboard.
  Widget _fading(Widget child) => Positioned.fill(
    child: FadeTransition(
      opacity: _text,
      child: Stack(clipBehavior: Clip.none, children: [child]),
    ),
  );

  /// The flap turns on its top edge. Until upright it lies over the pocket;
  /// after that it shows its lining and stands behind the card.
  Widget _flapLayer({required bool open}) => Positioned(
    left: _left,
    top: _top,
    width: 412,
    height: 226,
    child: AnimatedBuilder(
      animation: _flap,
      builder: (context, child) => Visibility(
        visible: (_flap.value > 0.5) == open,
        child: Transform(
          // The fold is 10 pixels below the top of the image.
          origin: const Offset(206, 10),
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0008)
            ..rotateX(_flap.value * math.pi),
          child: child,
        ),
      ),
      child: Image.asset(
        'assets/art/opening_${open ? 'lining' : 'flap'}.webp',
        excludeFromSemantics: true,
        filterQuality: FilterQuality.medium,
      ),
    ),
  );

  Widget _cardLayer() => Positioned(
    left: 144,
    top: 196,
    child: AnimatedBuilder(
      animation: _card,
      builder: (context, child) => Visibility(
        // Hidden behind the closed flap until the envelope opens.
        visible: _flap.value > 0,
        child: Transform.translate(
          offset: Offset(0, -104 * _card.value),
          child: child,
        ),
      ),
      child: Container(
        width: 300,
        height: 274,
        padding: const EdgeInsets.all(7),
        decoration: const BoxDecoration(
          color: Color(0xFFF3ECE1),
          borderRadius: BorderRadius.vertical(top: Radius.circular(120)),
          boxShadow: [BoxShadow(color: Color(0x40300008), blurRadius: 8)],
        ),
        child: Container(
          alignment: const Alignment(0, -0.45),
          decoration: BoxDecoration(
            color: const Color(0xFFE9DECF),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(114),
            ),
            border: Border.all(color: AppColors.maroon, width: 2),
          ),
          child: ExcludeSemantics(child: const CoupleNames(56)),
        ),
      ),
    ),
  );

  Widget _sealLayer() => At(
    294.5,
    393,
    width: 84,
    child: AnimatedBuilder(
      animation: _seal,
      builder: (context, child) => Opacity(
        opacity: 1 - _seal.value,
        child: Transform.scale(scale: 1 + 0.35 * _seal.value, child: child),
      ),
      child: Looping(
        duration: const Duration(milliseconds: 900),
        reverse: true,
        builder: (context, t, child) => Transform.scale(
          scale: 1 + 0.06 * Curves.easeInOut.transform(t),
          child: child,
        ),
        child: Image.asset(
          'assets/art/seal.webp',
          width: 80,
          excludeFromSemantics: true,
          filterQuality: FilterQuality.medium,
        ),
      ),
    ),
  );
}
