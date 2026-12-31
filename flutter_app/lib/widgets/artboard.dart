import 'package:flutter/material.dart';

import '../data/event_details.dart';
import '../theme/app_theme.dart';
import 'motion.dart';
import 'parallax.dart';

/// A section laid out in design pixels, 589 wide, and scaled to the screen.
///
/// Artwork and text share one coordinate system, so they always line up.
class Artboard extends StatelessWidget {
  const Artboard({super.key, required this.height, required this.children});

  static const width = 589.0;

  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.fitWidth,
    child: SizedBox(
      width: width,
      height: height,
      // The text is part of the artwork and scales with it.
      child: MediaQuery.withNoTextScaling(
        child: Stack(clipBehavior: Clip.none, children: children),
      ),
    ),
  );
}

/// An image from `assets/art`, placed by its top-left corner.
class Art extends StatelessWidget {
  const Art(
    this.name, {
    super.key,
    this.left = 0,
    this.top = 0,
    this.width = Artboard.width,
    this.depth = 0,
    this.limit = double.infinity,
    this.child,
  });

  final String name;
  final double left;
  final double top;
  final double width;

  /// Parallax speed and range. See [Parallax].
  final double depth;
  final double limit;

  /// Shown instead of the image, for artwork that moves.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final image =
        child ??
        Image.asset(
          'assets/art/$name.webp',
          width: width,
          excludeFromSemantics: true,
          filterQuality: FilterQuality.medium,
        );
    return Positioned(
      left: left,
      top: top,
      width: width,
      child: depth == 0
          ? image
          : Parallax(depth: depth, limit: limit, child: image),
    );
  }
}

/// Centres [child] on the point ([x], [y]), at most [width] wide.
class At extends StatelessWidget {
  const At(this.x, this.y, {super.key, required this.child, this.width = 500});

  final double x;
  final double y;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    left: x - width / 2,
    top: y,
    width: width,
    child: FractionalTranslation(
      translation: const Offset(0, -0.5),
      child: Center(
        heightFactor: 1,
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      ),
    ),
  );
}

/// One centred piece of text. Shrinks rather than exceeding [width].
class Label extends StatelessWidget {
  const Label(
    this.text,
    this.x,
    this.y,
    this.style, {
    super.key,
    this.width = 500,
    this.angle = 0,
  });

  final String text;
  final double x;
  final double y;
  final TextStyle style;
  final double width;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final label = Text(text, textAlign: TextAlign.center, style: style);
    return At(
      x,
      y,
      width: width,
      child: angle == 0 ? label : Transform.rotate(angle: angle, child: label),
    );
  }
}

/// "Ayie & Iza" on one line.
class CoupleNames extends StatelessWidget {
  const CoupleNames(this.size, {super.key, this.color = AppColors.maroon});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(EventDetails.coupleShort, style: AppText.script(size, color: color));
}

/// Maroon pill, as used for "Google Maps", "Call" and "Whatsapp".
class MaroonPill extends StatelessWidget {
  const MaroonPill(
    this.text, {
    super.key,
    required this.label,
    required this.onTap,
    this.width = 113,
    this.height = 32,
    this.fontSize = 22,
  });

  final String text;
  final String label;
  final VoidCallback onTap;
  final double width;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    label: label,
    hoverScale: 1.04,
    radius: 999,
    child: Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.maroon,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: AppText.serif(fontSize, color: AppColors.ivory, height: 1.1),
      ),
    ),
  );
}
