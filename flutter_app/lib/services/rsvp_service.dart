import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../data/event_details.dart';
import '../models/rsvp_response.dart';
import 'form_post_io.dart' if (dart.library.js_interop) 'form_post_web.dart';
import 'links.dart';

class RsvpException implements Exception {
  const RsvpException(this.message);
  final String message;
}

/// Submits RSVPs through Google Forms and reads them from Google Sheets, or
/// hands them to WhatsApp for couples without a form.
class RsvpService {
  /// Shared instance. Tests replace it with a fake.
  static RsvpService instance = RsvpService();

  /// Increments after each successful submission, so lists can reload.
  final ValueNotifier<int> submissions = ValueNotifier(0);

  Future<List<RsvpResponse>> fetchResponses() async {
    final Object? json;
    try {
      final res = await http.get(Uri.parse(EventDetails.responsesUrl!));
      json = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (e) {
      debugPrint('Error fetching responses: $e');
      throw const RsvpException('Unable to connect to server');
    }
    if (json is! Map || json['success'] != true) {
      throw const RsvpException('Failed to load responses');
    }
    final data = json['data'];
    return [
      if (data is List)
        for (final row in data)
          if (row is Map<String, dynamic>) RsvpResponse.fromJson(row),
    ];
  }

  static String whatsAppMessage({
    required String nama,
    required String kehadiran,
    required String pax,
    required String ucapan,
  }) => [
    'RSVP Majlis Perkahwinan ${EventDetails.coupleShort}',
    '',
    'Nama: ${nama.trim()}',
    'Kehadiran: $kehadiran',
    if (kehadiran == 'HADIR') 'Bilangan pax: $pax',
    if (ucapan.trim().isNotEmpty) 'Ucapan: ${ucapan.trim()}',
  ].join('\n');

  Future<void> submit({
    required String nama,
    required String kehadiran,
    required String pax,
    required String ucapan,
  }) async {
    const form = EventDetails.rsvpFormUrl;
    if (form == null) {
      final message = whatsAppMessage(
        nama: nama,
        kehadiran: kehadiran,
        pax: pax,
        ucapan: ucapan,
      );
      if (!await openWhatsApp(EventDetails.rsvpWhatsApp, message)) {
        throw const RsvpException('Could not open WhatsApp');
      }
      return;
    }
    await postForm(Uri.parse(form), {
      EventDetails.entryNama: nama,
      EventDetails.entryKehadiran: kehadiran,
      EventDetails.entryPax: pax,
      EventDetails.entryUcapan: ucapan,
    });
    submissions.value++;
  }
}
