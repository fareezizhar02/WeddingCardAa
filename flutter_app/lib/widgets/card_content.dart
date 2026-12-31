import 'package:flutter/material.dart';

import '../controllers/auto_scroll_engine.dart';
import '../data/event_details.dart';
import '../theme/app_theme.dart';
import 'bottom_nav.dart';
import 'motion.dart';
import 'screen_deco.dart';
import 'sections/cover_section.dart';
import 'sections/date_sections.dart';
import 'sections/doa_section.dart';
import 'sections/event_sections.dart';
import 'sections/responses_section.dart';

/// Every section of the card, top to bottom, each on a screen of its own.
class CardContent extends StatelessWidget {
  const CardContent({
    super.key,
    required this.sectionKeys,
    required this.doaBoxKey,
    required this.onSaveDate,
    required this.onRsvp,
    required this.onLeaveDoa,
    required this.onBackToTop,
  });

  final Map<CardSection, GlobalKey> sectionKeys;
  final Key doaBoxKey;
  final VoidCallback onSaveDate;
  final VoidCallback onRsvp;

  /// Swiping past the end (1) or the start (-1) of the doa.
  final ValueChanged<int>? onLeaveDoa;
  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const _Screen(child: CoverSection()),
      _section(
        CardSection.countdown,
        const RevealOnScroll.fadeUp(child: CountdownSection()),
      ),
      _section(
        CardSection.calendar,
        RevealOnScroll.fadeUp(child: CalendarSection(onSaveDate: onSaveDate)),
      ),
      _section(
        CardSection.invitation,
        const RevealOnScroll.scale(child: InvitationSection()),
      ),
      _section(
        CardSection.aturCara,
        const RevealOnScroll.fadeUp(child: AturCaraSection()),
      ),
      _section(
        CardSection.location,
        const RevealOnScroll.fadeUp(child: LocationSection()),
      ),
      _section(
        CardSection.rsvp,
        RevealOnScroll.fadeUp(child: RsvpSection(onRsvp: onRsvp)),
      ),
      if (EventDetails.dressCode.isNotEmpty)
        _section(
          CardSection.dressCode,
          const RevealOnScroll.fadeUp(child: DressCodeSection()),
        ),
      _section(
        CardSection.doa,
        _Shrink(
          child: RevealOnScroll.fadeUp(
            child: DoaSection(key: doaBoxKey, onLeave: onLeaveDoa),
          ),
        ),
      ),
      if (EventDetails.responsesUrl != null)
        _section(
          CardSection.responses,
          const _Shrink(child: ResponsesSection()),
        ),
      _section(
        CardSection.contact,
        RevealOnScroll.fadeUp(child: ContactSection(onBackToTop: onBackToTop)),
      ),
    ],
  );

  Widget _section(CardSection section, Widget child) => _Screen(
    key: sectionKeys[section],
    section: section,
    footer: section == CardSection.contact ? const Credit() : null,
    child: child,
  );
}

/// Exactly one screen tall, with [child] centred above the bottom bar.
/// Artboards shrink to fit the space by themselves. On a sideways phone that
/// would be unreadable, so there the sections are taller than the screen.
class _Screen extends StatelessWidget {
  const _Screen({super.key, this.section, this.footer, required this.child});

  /// Whose decorations to show. None when sideways: there is no space.
  final CardSection? section;

  /// Shown at the bottom of the screen, just above the bottom bar.
  final Widget? footer;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    height: context.isSideways ? null : context.screenHeight,
    constraints: BoxConstraints(
      minHeight: context.screenHeight,
      maxWidth: context.isSideways ? 460 : double.infinity,
    ),
    padding: EdgeInsets.only(
      top: MediaQuery.paddingOf(context).top + (context.isTiny ? 6 : 12),
      bottom: BottomNav.heightOf(context) + (context.isTiny ? 6 : 12),
    ),
    alignment: Alignment.center,
    child: switch (section) {
      final section? when !context.isSideways => Stack(
        alignment: Alignment.bottomCenter,
        children: [
          ScreenDeco(section: section, child: child),
          ?footer,
        ],
      ),
      _ when footer == null => child,
      _ => Column(mainAxisSize: MainAxisSize.min, children: [child, ?footer]),
    },
  );
}

/// Gives a card side margins, and scales it down if it is too tall.
class _Shrink extends StatelessWidget {
  const _Shrink({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(width: constraints.maxWidth, child: child),
      ),
    ),
  );
}
