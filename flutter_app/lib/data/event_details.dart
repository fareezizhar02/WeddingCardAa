import 'package:flutter/painting.dart';

/// Everything about the couple and their event, in one place.
///
/// For a new card, change this file, the seal's initials in
/// `tool/art/lib3d.js`, and the names listed in the README.
abstract final class EventDetails {
  // Couple
  static const groomShort = 'Ayie';
  static const brideShort = 'Iza';
  static const coupleShort = '$groomShort & $brideShort';
  static const initials = ('A', 'I');
  static const groom = 'Muhammad Azuwary';
  static const groomFather = 'Anuar';
  static const bride = 'Nurizazi';
  static const brideParents = 'Zulkifli bin Embong & Roaziah binti Saari';
  static const groomFull = 'Muhammad Azuwary Bin Anuar';
  static const brideFull = 'Nurizazi Binti Zulkifli';
  static const hashtag = '#AyieIzaForever';

  // Event
  static const eventType = 'Walimatul Urus\n& Akad Nikah';
  static const dateLong = 'Sabtu, 20 Mac 2027';
  static const timeRange = '11:30 AM - 4:00 PM';
  static final countdownTarget = DateTime(2027, 3, 20, 11, 30);

  /// Month shown on the medallion and above the calendar.
  static const monthName = 'Mac';

  static const programme = [
    ProgrammeEntry('11.30 AM', 'Majlis Bermula', 'icon_arch'),
    ProgrammeEntry('4.00 PM', 'Majlis Tamat', 'icon_car'),
  ];

  /// Outfit colours for guests. The section is hidden while this is empty.
  /// Example: `DressColour('Silver', Color(0xFFB9BCC4))`.
  static const dressCode = <DressColour>[];

  // Place
  static const addressCard =
      'LOT 7100A, KAMPUNG\nPADANG AIR, JALAN LUBUK\n'
      'TUMAN, 21060 KUALA NERUS,\nTERENGGANU';
  static const googleMapsUrl = 'https://maps.app.goo.gl/qFuPWsoKMRptEEyJ7';

  /// The same point as [googleMapsUrl].
  static const wazeUrl =
      'https://waze.com/ul?ll=5.350075,103.079811&navigate=yes';

  // Calendar entry
  static const calendarTitle = 'Majlis Perkahwinan $coupleShort';
  static const calendarFile = 'Ayie-Iza-Wedding.ics';
  static const calendarLocation =
      'Lot 7100A, Kampung Padang Air, Jalan Lubuk Tuman, '
      '21060 Kuala Nerud, Terengganu';
  static const calendarDescription =
      'Sila hadir memeriahkan majlis kami. Terima kasih!';
  static const timezone = 'Asia/Kuala_Lumpur';
  static const startUtc = '20270320T033000Z';
  static const endUtc = '20270320T080000Z';
  static const startLocal = '20270320T113000';
  static const endLocal = '20270320T160000';

  static const contacts = [
    Contact(
      name: 'Roaziah binti Saari',
      role: 'Ibu Pengantin Perempuan',
      phone: '+60103639728',
    ),
    Contact(
      name: 'Hajar Azira binti Zulkifli',
      role: 'Keluarga Pengantin Perempuan',
      phone: '+601153605182',
    ),
  ];

  // Music
  static const songTitle = 'Sinar Cinta';
  static const songArtist = 'Hafiz Suip';
  static const songUrl = 'https://youtu.be/oLEBqWFVZEc';

  /// Music file, such as `assets/music/lagu.mp3`. While this is null, the play
  /// buttons open [songUrl] instead.
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? musicAsset = 'assets/music/sinar-cinta.mp3';

  /// Photo of the couple, shown on the record. Null shows their names.
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? songImage = 'assets/images/lagu.jpg';

  /// Where in the song to start.
  static const musicStart = Duration(seconds: 53);

  // RSVP
  /// Shown under the RSVP envelope, if there is one. Example: '16 April 2026'.
  static const String? rsvpDeadline = null;

  /// Receives the RSVPs while [rsvpFormUrl] is null.
  static const rsvpWhatsApp = '+601125619138';

  /// Google Form that stores RSVPs, and the Apps Script that lists them. Each
  /// couple needs their own. Without [responsesUrl], the wishes section and the
  /// `/responses` page are hidden.
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? rsvpFormUrl =
      'https://docs.google.com/forms/d/e/1FAIpQLSdUHczhq6ruY-oAi4OnOTgYnpg5F5N1T2t6SnQttozAA2HbzA/formResponse';
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? responsesUrl =
      'https://script.google.com/macros/s/AKfycbyZE5tfoQGlwG-xuqbiIzJzT4Q8gnRtL_Sn7FsZZzvHWPzzUCXa_J3ESGjvbgVxCbxdXQ/exec';
  static const entryNama = 'entry.1243847992';
  static const entryKehadiran = 'entry.1989445514';
  static const entryPax = 'entry.1495403671';
  static const entryUcapan = 'entry.555144507';
}

class ProgrammeEntry {
  const ProgrammeEntry(this.time, this.title, this.icon);

  final String time;
  final String title;

  /// File name in `assets/art`, without its extension.
  final String icon;
}

class DressColour {
  const DressColour(this.name, this.color);

  final String name;
  final Color color;
}

class Contact {
  const Contact({required this.name, required this.role, required this.phone});

  final String name;
  final String role;
  final String phone;
}
