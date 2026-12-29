import '../data/event_details.dart';
import 'ics_save_io.dart' if (dart.library.js_interop) 'ics_save_web.dart';
import 'links.dart';

abstract final class CalendarService {
  static Uri get googleCalendarUrl =>
      Uri.https('calendar.google.com', '/calendar/render', {
        'action': 'TEMPLATE',
        'text': EventDetails.calendarTitle,
        'dates': '${EventDetails.startUtc}/${EventDetails.endUtc}',
        'details': EventDetails.calendarDescription,
        'location': EventDetails.calendarLocation,
        'ctz': EventDetails.timezone,
      });

  static Future<void> openGoogleCalendar() =>
      openLink(googleCalendarUrl.toString());

  static Future<void> saveIcs() =>
      saveIcsFile(EventDetails.calendarFile, buildIcs(DateTime.now()));

  static String buildIcs(DateTime now) => [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Wedding Invitation//CalendarSheet//EN',
    'CALSCALE:GREGORIAN',
    'METHOD:PUBLISH',
    'BEGIN:VEVENT',
    'UID:wedding-${now.millisecondsSinceEpoch}@weddingcard',
    'DTSTAMP:${_utcStamp(now)}',
    'SUMMARY:${_escape(EventDetails.calendarTitle)}',
    'DESCRIPTION:${_escape(EventDetails.calendarDescription)}',
    'LOCATION:${_escape(EventDetails.calendarLocation)}',
    'DTSTART;TZID=${EventDetails.timezone}:${EventDetails.startLocal}',
    'DTEND;TZID=${EventDetails.timezone}:${EventDetails.endLocal}',
    'STATUS:CONFIRMED',
    'SEQUENCE:0',
    'END:VEVENT',
    'END:VCALENDAR',
  ].join('\r\n');

  /// `2026-04-18T03:00:00.000Z` becomes `20260418T030000Z`.
  static String _utcStamp(DateTime date) {
    final seconds = date.toUtc().toIso8601String().split('.').first;
    return '${seconds.replaceAll(RegExp('[-:]'), '')}Z';
  }

  static String _escape(String text) => text
      .replaceAll(r'\', r'\\')
      .replaceAll('\n', r'\n')
      .replaceAll(',', r'\,')
      .replaceAll(';', r'\;');
}
