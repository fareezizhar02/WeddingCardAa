import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_invitation/data/event_details.dart';
import 'package:wedding_invitation/models/rsvp_response.dart';
import 'package:wedding_invitation/services/calendar_service.dart';
import 'package:wedding_invitation/services/rsvp_service.dart';

void main() {
  group('parseTimestamp', () {
    test('reads the JavaScript date format sent by the Apps Script', () {
      expect(
        RsvpResponse.parseTimestamp(
          'Mon Feb 02 2026 09:53:24 GMT+0800 (Singapore Standard Time)',
        ),
        DateTime.utc(2026, 2, 2, 1, 53, 24),
      );
    });

    test('reads ISO 8601 and epoch milliseconds', () {
      final expected = DateTime.utc(2026, 2, 2, 1, 53, 24);
      expect(
        RsvpResponse.parseTimestamp('2026-02-02T09:53:24+08:00'),
        expected,
      );
      expect(
        RsvpResponse.parseTimestamp(expected.millisecondsSinceEpoch),
        expected,
      );
    });

    test('returns null for missing or unreadable values', () {
      expect(RsvpResponse.parseTimestamp(null), isNull);
      expect(RsvpResponse.parseTimestamp('esok'), isNull);
    });
  });

  test('summarises attendance and sorts wishes newest first', () {
    final responses = [
      {
        'nama': 'A',
        'kehadiran': 'HADIR',
        'pax': '2',
        'ucapan': 'lama',
        'createdAt': 'Mon Feb 02 2026 09:53:24 GMT+0800 (SST)',
      },
      {'nama': 'B', 'kehadiran': 'hadir ', 'pax': 3, 'ucapan': '  '},
      {
        'nama': 'C',
        'kehadiran': 'TIDAK HADIR',
        'pax': '1',
        'ucapan': 'baru',
        'createdAt': 'Tue Mar 03 2026 09:53:24 GMT+0800 (SST)',
      },
      {'nama': null, 'kehadiran': null, 'pax': null, 'ucapan': 'tiada tarikh'},
    ].map(RsvpResponse.fromJson).toList();

    expect(responses.attendingPax, 5);
    expect(responses.notAttendingCount, 1);
    expect(responses.wishes.map((r) => r.ucapan), [
      'baru',
      'lama',
      'tiada tarikh',
    ]);
  });

  test('the date, weekday and calendar times agree', () {
    final date = EventDetails.countdownTarget;
    expect(date.weekday, DateTime.saturday);
    expect(EventDetails.dateLong, 'Sabtu, 20 Mac 2027');
    final start = DateTime.parse(EventDetails.startUtc);
    expect(start.add(const Duration(hours: 8)).hour, date.hour);
    expect(start.minute, date.minute);
  });

  test('writes the RSVP as a WhatsApp message', () {
    String message(String kehadiran, String ucapan) =>
        RsvpService.whatsAppMessage(
          nama: ' Ali ',
          kehadiran: kehadiran,
          pax: '2',
          ucapan: ucapan,
        );
    expect(
      message('HADIR', 'Tahniah!'),
      'RSVP Majlis Perkahwinan Ayie & Iza\n\nNama: Ali\nKehadiran: HADIR\n'
      'Bilangan pax: 2\nUcapan: Tahniah!',
    );
    expect(message('TIDAK HADIR', ''), endsWith('Kehadiran: TIDAK HADIR'));
  });

  test('builds the calendar file and the Google Calendar link', () {
    final ics = CalendarService.buildIcs(DateTime.utc(2026, 1, 2, 3, 4, 5));
    expect(ics, contains('DTSTAMP:20260102T030405Z\r\n'));
    expect(ics, contains('DTSTART;TZID=Asia/Kuala_Lumpur:20270320T113000'));
    expect(ics, contains(r'LOCATION:Lot 7100A\, Kampung Padang Air\, '));

    final params = CalendarService.googleCalendarUrl.queryParameters;
    expect(params['dates'], '20270320T033000Z/20270320T080000Z');
    expect(params['text'], 'Majlis Perkahwinan Ayie & Iza');
  });
}
