import 'package:flutter/material.dart';

import '../../data/event_details.dart';
import '../../services/links.dart';
import '../../theme/app_theme.dart';
import '../alive.dart';
import '../artboard.dart';
import '../motion.dart';

/// The invitation itself, on a maroon plaque.
class InvitationSection extends StatelessWidget {
  const InvitationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final body = AppText.serif(19.5, color: AppColors.ivory);
    final name = AppText.script(64, color: AppColors.ivory);
    final parents = AppText.slab(19, color: AppColors.ivory);
    final relation = parents.copyWith(fontStyle: FontStyle.italic);

    return Artboard(
      height: 760,
      children: [
        const Art('plaque'),
        const Art(
          'plaque_flowers',
          left: 360,
          width: 180,
          depth: 0.3,
          limit: 90,
        ),
        // The basmala as one calligraphic glyph.
        Label(
          '\uFDFD',
          290,
          158,
          AppText.arabic(46).copyWith(color: AppColors.ivory, height: 1.2),
          width: 260,
        ),
        Label('Assalamualaikum wbt', 290, 213, body),
        Label(
          'Dengan penuh rasa syukur, kami menjemput',
          290,
          247,
          body,
          width: 378,
        ),
        Label(
          'Dato/Datin/Tuan/Puan/Cik',
          290,
          274,
          AppText.italic(22, color: AppColors.ivory),
        ),
        Label('ke majlis perkahwinan puteri kami', 290, 301, body),
        Label(EventDetails.bride, 290, 358, name, width: 400),
        Label('Puteri kepada', 290, 405, relation),
        Label(EventDetails.brideParents, 290, 432, parents, width: 386),
        Label(
          'dengan pilihan hatinya',
          290,
          484,
          AppText.italic(25, color: AppColors.ivory),
        ),
        Label(EventDetails.groom, 290, 545, name, width: 335),
        Label('Putera kepada', 290, 592, relation),
        Label(EventDetails.groomFather, 290, 619, parents),
      ],
    );
  }
}

/// Programme of the day, framed by curtains.
class AturCaraSection extends StatelessWidget {
  const AturCaraSection({super.key});

  @override
  Widget build(BuildContext context) => Artboard(
    height: 520,
    children: [
      const Art('curtain'),
      Label('Aturcara Majlis', 294, 240, AppText.script(43), width: 204),
      for (final (index, entry) in EventDetails.programme.indexed) ...[
        Art(entry.icon, left: 176, top: 282 + index * 104, width: 74),
        Label(
          entry.time,
          342,
          305 + index * 104,
          AppText.slab(24, color: AppColors.maroon),
        ),
        Label(
          entry.title,
          342,
          335 + index * 104,
          AppText.slab(19, color: AppColors.maroon),
          width: 160,
        ),
      ],
    ],
  );
}

/// Part of the tall "letter" artwork, which ties the venue to the RSVP envelope.
class _Letter extends StatelessWidget {
  const _Letter({required this.from, required this.to, required this.cuts});

  final double from;
  final double to;

  /// Shapes removed from the artwork, to finish the ribbon where it is cut.
  final List<List<Offset>> cuts;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    top: 0,
    width: Artboard.width,
    height: to - from,
    child: ClipPath(
      clipper: _LetterClipper(from, cuts),
      child: Stack(
        clipBehavior: Clip.none,
        children: [Art('letter', top: -from)],
      ),
    ),
  );
}

class _LetterClipper extends CustomClipper<Path> {
  const _LetterClipper(this.from, this.cuts);

  final double from;
  final List<List<Offset>> cuts;

  @override
  Path getClip(Size size) {
    final removed = Path();
    for (final cut in cuts) {
      removed.addPolygon(cut, true);
    }
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      removed.shift(Offset(0, -from)),
    );
  }

  @override
  bool shouldReclip(_LetterClipper oldClipper) =>
      from != oldClipper.from || cuts != oldClipper.cuts;
}

/// The venue on a doily, tied with a bow.
class LocationSection extends StatelessWidget {
  const LocationSection({super.key});

  @override
  Widget build(BuildContext context) => Artboard(
    height: 800,
    children: [
      const Art(
        'letter_sprigs',
        left: 320,
        width: 160,
        depth: -0.3,
        limit: 110,
      ),
      const _Letter(
        from: 0,
        to: 796,
        // A notch, like the ends of the bow.
        cuts: [
          [Offset(288, 797), Offset(301, 785), Offset(312, 797)],
        ],
      ),
      const Art('icon_map', left: 320, top: 226, width: 44),
      Label(
        EventDetails.addressCard,
        342,
        326,
        AppText.serif(20, height: 1.25),
        width: 212,
      ),
      At(
        342,
        405,
        width: 200,
        child: MaroonPill(
          'Google Maps',
          label: 'Buka Google Maps',
          onTap: () => openLink(EventDetails.googleMapsUrl),
          width: 160,
          height: 42,
          fontSize: 25,
        ),
      ),
      At(
        342,
        449,
        width: 120,
        child: MaroonPill(
          'Waze',
          label: 'Buka Waze',
          onTap: () => openLink(EventDetails.wazeUrl),
          width: 92,
          height: 32,
        ),
      ),
    ],
  );
}

/// The heart in the envelope. Tapping anywhere on it opens the RSVP form.
class RsvpSection extends StatelessWidget {
  const RsvpSection({super.key, required this.onRsvp});

  final VoidCallback onRsvp;

  static const _tilt = -0.16;

  /// Where this part of the artwork starts.
  static const _top = 868.0;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onRsvp,
    label: 'Buka borang RSVP',
    hoverScale: 1.02,
    radius: 24,
    child: _artwork(),
  );

  Widget _artwork() => Artboard(
    height: 1420 - _top,
    children: [
      const _Letter(
        from: _top,
        to: 1330,
        // The end of the ribbon, above the heart and through its lace.
        cuts: [
          [
            Offset(393, 867),
            Offset(412, 867),
            Offset(408, 886),
            Offset(399, 883),
          ],
          [
            Offset(404, 889),
            Offset(407, 889),
            Offset(407, 895),
            Offset(404, 895),
          ],
          [
            Offset(400, 897),
            Offset(405, 897),
            Offset(405, 905),
            Offset(400, 905),
          ],
          [
            Offset(402, 906),
            Offset(406, 906),
            Offset(406, 914),
            Offset(402, 914),
          ],
        ],
      ),
      const Art(
        'letter_butterflies',
        left: 60,
        top: 890 - _top,
        width: 460,
        depth: 0.7,
        child: Butterflies.apart(),
      ),
      At(
        291,
        1010 - _top,
        width: 230,
        child: SizedBox(
          width: 220,
          height: 170,
          child: Transform.rotate(
            angle: _tilt,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'R',
                    style: AppText.script(
                      84,
                      height: 1,
                    ).copyWith(letterSpacing: 22),
                    children: [
                      TextSpan(
                        text: 'SVP',
                        style: AppText.serif(54, height: 1),
                      ),
                    ],
                  ),
                ),
                Text('DI SINI', style: AppText.serif(25, height: 1)),
              ],
            ),
          ),
        ),
      ),
      Label(
        EventDetails.rsvpDeadline == null
            ? 'Sila sahkan kehadiran anda'
            : 'Sila sahkan kehadiran anda\nsebelum ${EventDetails.rsvpDeadline}',
        294,
        1372 - _top,
        AppText.serif(26, height: 1.3),
      ),
    ],
  );
}

/// Suggested outfit colours. Hidden while [EventDetails.dressCode] is empty.
class DressCodeSection extends StatelessWidget {
  const DressCodeSection({super.key, this.colours = EventDetails.dressCode});

  final List<DressColour> colours;

  @override
  Widget build(BuildContext context) => Artboard(
    height: 170 + ((colours.length + 2) ~/ 3) * 150,
    children: [
      Label('Dress', 252, 45, AppText.script(100)),
      Label('Code', 362, 90, AppText.serif(60, height: 1)),
      for (final (index, colour) in colours.indexed) ...[
        At(
          120 + 164.0 * (index % 3),
          200 + 150.0 * (index ~/ 3),
          width: 92,
          child: Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(colour.color, Colors.white, 0.45)!,
                  colour.color,
                  Color.lerp(colour.color, Colors.white, 0.3)!,
                  Color.lerp(colour.color, Colors.black, 0.25)!,
                ],
              ),
            ),
          ),
        ),
        Label(
          colour.name,
          120 + 164.0 * (index % 3),
          264 + 150.0 * (index ~/ 3),
          AppText.slab(19, color: AppColors.maroon),
        ),
      ],
    ],
  );
}

/// Who made the card, at the very end, just above the bottom bar.
class Credit extends StatelessWidget {
  const Credit({super.key});

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: Text('Direka oleh FareeZanis', style: AppText.serif(14)),
  );
}

/// Family representatives, then a button back to the top.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key, required this.onBackToTop});

  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) => Artboard(
    height: 570,
    children: [
      Label('Hubungi', 294, 60, AppText.script(100)),
      for (final (index, contact) in EventDetails.contacts.indexed)
        ..._contact(contact, index == 0 ? 160 : 428, 200),
      At(
        294,
        425,
        width: 80,
        child: Tappable(
          onTap: onBackToTop,
          label: 'Kembali ke atas',
          hoverScale: 1.06,
          radius: 999,
          child: Container(
            width: 65,
            height: 65,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.maroon,
            ),
            child: const Icon(
              Icons.undo_rounded,
              size: 36,
              color: AppColors.ivory,
            ),
          ),
        ),
      ),
      Label('Kembali', 294, 478, AppText.serif(23)),
      Label(EventDetails.hashtag, 294, 540, AppText.serif(24)),
    ],
  );

  List<Widget> _contact(Contact contact, double x, double y) => [
    Label(contact.name, x, y, AppText.serif(23), width: 250),
    Label('(${contact.role})', x, y + 30, AppText.serif(17), width: 250),
    At(
      x,
      y + 68,
      width: 140,
      child: MaroonPill(
        'Call',
        label: 'Telefon ${contact.name}',
        onTap: () => callPhone(contact.phone),
      ),
    ),
    At(
      x,
      y + 112,
      width: 140,
      child: MaroonPill(
        'Whatsapp',
        label: 'WhatsApp ${contact.name}',
        onTap: () => openWhatsApp(contact.phone),
      ),
    ),
  ];
}
