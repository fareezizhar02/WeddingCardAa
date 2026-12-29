import 'package:flutter/material.dart';

import '../controllers/auto_scroll_engine.dart';
import '../controllers/music_controller.dart';
import '../data/event_details.dart';
import 'bottom_nav.dart';
import 'motion.dart';
import 'sections/cover_section.dart';
import 'sections/date_sections.dart';
import 'sections/doa_section.dart';
import 'sections/event_sections.dart';
import 'sections/responses_section.dart';

/// Every section of the card, top to bottom. Each fades in when reached.
class CardContent extends StatelessWidget {
  const CardContent({
    super.key,
    required this.music,
    required this.sectionKeys,
    required this.onSaveDate,
    required this.onRsvp,
    required this.onBackToTop,
  });

  final MusicController music;
  final Map<CardSection, GlobalKey> sectionKeys;
  final VoidCallback onSaveDate;
  final VoidCallback onRsvp;
  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      CoverSection(music: music),
      const SizedBox(height: 28),
      _tourStop(
        CardSection.countdown,
        const RevealOnScroll.fadeUp(child: CountdownSection()),
      ),
      const SizedBox(height: 28),
      RevealOnScroll.fadeUp(child: CalendarSection(onSaveDate: onSaveDate)),
      const SizedBox(height: 28),
      _tourStop(
        CardSection.invitation,
        const RevealOnScroll.scale(child: InvitationSection()),
      ),
      const SizedBox(height: 28),
      _tourStop(
        CardSection.aturCara,
        const RevealOnScroll.fadeUp(child: AturCaraSection()),
      ),
      _tourStop(
        CardSection.location,
        RevealOnScroll.fadeUp(
          child: LocationRsvpSection(
            onRsvp: onRsvp,
            rsvpKey: sectionKeys[CardSection.rsvp],
          ),
        ),
      ),
      if (EventDetails.dressCode.isNotEmpty)
        const RevealOnScroll.fadeUp(child: DressCodeSection()),
      const SizedBox(height: 28),
      _tourStop(
        CardSection.doa,
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: RevealOnScroll.fadeUp(child: DoaSection()),
        ),
      ),
      if (EventDetails.responsesUrl != null) ...[
        const SizedBox(height: 40),
        _tourStop(
          CardSection.responses,
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: ResponsesSection(),
          ),
        ),
      ],
      const SizedBox(height: 40),
      _tourStop(
        CardSection.contact,
        RevealOnScroll.fadeUp(child: ContactSection(onBackToTop: onBackToTop)),
      ),
      SizedBox(height: BottomNav.heightOf(context) + 16),
    ],
  );

  Widget _tourStop(CardSection section, Widget child) =>
      KeyedSubtree(key: sectionKeys[section], child: child);
}
