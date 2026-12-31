import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/auto_scroll_engine.dart';
import 'alive.dart';
import 'motion.dart';
import 'parallax.dart';

/// A petal or a pair of butterflies in the free space around a section.
class _Piece {
  const _Piece.butterflies(
    this.x,
    this.y, {
    this.below = false,
    this.size = 0.17,
    this.angle = 0,
    this.flip = false,
  }) : petal = null,
       smallest = 36,
       depth = 0.9;

  const _Piece.maroon(
    this.x,
    this.y, {
    this.below = false,
    this.size = 0.1,
    this.angle = 0,
  }) : petal = 'petal_maroon',
       smallest = 18,
       depth = 0.5,
       flip = false;

  const _Piece.cream(this.x, this.y, {this.below = false, this.angle = 0})
    : petal = 'petal_cream',
      size = 0.09,
      smallest = 18,
      depth = 0.3,
      flip = false;

  /// Petal in `assets/art`, or null for butterflies.
  final String? petal;

  /// Place in the free space, from 0 (left, top) to 1 (right, bottom).
  final double x;
  final double y;

  /// In the space below the section, rather than above it.
  final bool below;

  /// Width, as a part of the width of the screen.
  final double size;

  /// Left out when there is no space for this width.
  final double smallest;
  final double angle;
  final bool flip;

  /// See [Parallax].
  final double depth;
}

/// A few for each section, never in the same places. The bottom right is left
/// free for the music button.
const _pieces = <CardSection, List<_Piece>>{
  CardSection.countdown: [
    _Piece.butterflies(0.82, 0.62),
    _Piece.maroon(0.12, 0.4, angle: 0.6),
    _Piece.cream(0.3, 0.45, below: true, angle: 2.2),
  ],
  CardSection.calendar: [
    _Piece.butterflies(0.14, 0.6, flip: true),
    _Piece.cream(0.74, 0.3, angle: 1.2),
    _Piece.maroon(0.22, 0.55, below: true, angle: 2.6),
  ],
  CardSection.invitation: [
    _Piece.butterflies(0.12, 0.5, below: true, angle: 0.2),
    _Piece.cream(0.35, 0.4, angle: 0.5),
  ],
  CardSection.aturCara: [
    _Piece.butterflies(0.5, 0.45, below: true, size: 0.19),
    _Piece.maroon(0.3, 0.35, angle: 1.9),
    _Piece.cream(0.62, 0.7, angle: 0.3),
  ],
  CardSection.location: [
    _Piece.butterflies(0.76, 0.6, flip: true),
    _Piece.cream(0.16, 0.4, below: true, angle: 1.4),
  ],
  // The envelope has butterflies of its own.
  CardSection.rsvp: [
    _Piece.maroon(0.2, 0.3, angle: 0.9),
    _Piece.cream(0.68, 0.65, angle: 2.4),
    _Piece.maroon(0.42, 0.6, below: true, size: 0.08, angle: 2.9),
  ],
  CardSection.dressCode: [
    _Piece.butterflies(0.2, 0.5),
    _Piece.maroon(0.8, 0.4, angle: 1.1),
  ],
  CardSection.doa: [
    _Piece.butterflies(0.5, 0.45, size: 0.15, flip: true),
    _Piece.cream(0.2, 0.5, below: true, angle: 0.8),
  ],
  CardSection.responses: [
    _Piece.butterflies(0.84, 0.75),
    _Piece.maroon(0.18, 0.6, angle: 2.1),
    _Piece.cream(0.4, 0.35, below: true, angle: 0.4),
  ],
  CardSection.contact: [
    _Piece.butterflies(0.2, 0.65, angle: -0.2),
    _Piece.maroon(0.72, 0.4, angle: 0.2),
    _Piece.cream(0.16, 0.5, below: true, angle: 1.7),
  ],
};

/// Centres [child] on its screen, with the petals and butterflies of [section]
/// around it. They stay in the free space, so they never cover the section.
class ScreenDeco extends StatelessWidget {
  const ScreenDeco({super.key, required this.section, required this.child});

  final CardSection section;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pieces = _pieces[section] ?? const [];
    return CustomMultiChildLayout(
      delegate: _DecoLayout(pieces),
      children: [
        // Behind the section.
        for (final (index, piece) in pieces.indexed)
          LayoutId(id: index, child: _Deco(piece)),
        // Slightly faster than the page, so that two sections part as they pass.
        LayoutId(
          id: _DecoLayout.section,
          child: Parallax(depth: 0.15, takesTaps: true, child: child),
        ),
      ],
    );
  }
}

class _DecoLayout extends MultiChildLayoutDelegate {
  _DecoLayout(this.pieces);

  static const section = 'section';

  final List<_Piece> pieces;

  @override
  void performLayout(Size size) {
    final box = layoutChild(section, BoxConstraints.loose(size));
    final gap = (size.height - box.height) / 2;
    positionChild(section, Offset((size.width - box.width) / 2, gap));

    for (final (index, piece) in pieces.indexed) {
      var side = math.min(gap, size.width * piece.size);
      if (side < piece.smallest) side = 0;
      layoutChild(index, BoxConstraints.tight(Size.square(side)));
      positionChild(
        index,
        Offset(
          (size.width - side) * piece.x,
          (piece.below ? size.height - gap : 0) + (gap - side) * piece.y,
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_DecoLayout oldDelegate) => oldDelegate.pieces != pieces;
}

class _Deco extends StatelessWidget {
  const _Deco(this.piece);

  final _Piece piece;

  @override
  Widget build(BuildContext context) {
    final phase = piece.x * 7 + piece.y * 3;
    return IgnorePointer(
      child: RevealOnScroll(
        delay: const Duration(milliseconds: 200),
        duration: const Duration(milliseconds: 1000),
        scale: 0.9,
        margin: 20,
        child: Parallax(
          depth: piece.depth,
          child: switch (piece.petal) {
            final petal? => FloatingPetal(
              petal,
              angle: piece.angle,
              phase: phase,
            ),
            null => Transform.rotate(
              angle: piece.angle,
              child: Transform.flip(
                flipX: piece.flip,
                child: Butterflies.pair(phase: phase),
              ),
            ),
          },
        ),
      ),
    );
  }
}
