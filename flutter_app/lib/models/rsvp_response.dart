/// One RSVP row from the Google Sheet.
class RsvpResponse {
  const RsvpResponse({
    this.nama = '',
    this.ucapan = '',
    this.kehadiran = '',
    this.pax = 0,
    this.createdAt,
  });

  factory RsvpResponse.fromJson(Map<String, dynamic> json) => RsvpResponse(
    nama: _text(json['nama']),
    ucapan: _text(json['ucapan']),
    kehadiran: _text(json['kehadiran']).toUpperCase(),
    pax: _parsePax(json['pax']),
    createdAt: parseTimestamp(json['createdAt']),
  );

  final String nama;
  final String ucapan;
  final String kehadiran;
  final int pax;
  final DateTime? createdAt;

  static String _text(Object? value) => (value ?? '').toString().trim();

  static int _parsePax(Object? raw) {
    if (raw is num) return raw > 0 ? raw.toInt() : 0;
    return int.tryParse(_text(raw).replaceAll(RegExp(r'\D'), '')) ?? 0;
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static final _jsDate = RegExp(
    r'^\w{3} (\w{3}) (\d{1,2}) (\d{4}) (\d{2}):(\d{2}):(\d{2})'
    r'(?: GMT([+-])(\d{2})(\d{2}))?',
  );

  /// Accepts epoch milliseconds, ISO 8601, and the JavaScript
  /// `Date.toString()` format the Apps Script returns, for example
  /// `Mon Feb 02 2026 09:53:24 GMT+0800 (Singapore Standard Time)`.
  static DateTime? parseTimestamp(Object? raw) {
    if (raw == null) return null;
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(raw.toInt(), isUtc: true);
    }
    final text = raw.toString().trim();
    final iso = DateTime.tryParse(text);
    if (iso != null) return iso.toUtc();

    final m = _jsDate.firstMatch(text);
    if (m == null) return null;
    final month = _months.indexOf(m[1]!) + 1;
    if (month == 0) return null;
    int n(int group) => int.parse(m[group]!);
    final wallClock = DateTime.utc(n(3), month, n(2), n(4), n(5), n(6));
    if (m[7] == null) return wallClock;
    final offset = Duration(hours: n(8), minutes: n(9));
    return m[7] == '+' ? wallClock.subtract(offset) : wallClock.add(offset);
  }
}

extension RsvpSummary on List<RsvpResponse> {
  int get attendingPax =>
      where((r) => r.kehadiran == 'HADIR').fold(0, (sum, r) => sum + r.pax);

  int get notAttendingCount =>
      where((r) => r.kehadiran == 'TIDAK HADIR').length;

  /// Responses with a wish, newest first. Undated ones keep their order, last.
  List<RsvpResponse> get wishes {
    final items = where((r) => r.ucapan.isNotEmpty).indexed.toList();
    items.sort((a, b) {
      final ta = a.$2.createdAt, tb = b.$2.createdAt;
      if (ta == null && tb == null) return a.$1.compareTo(b.$1);
      if (ta == null) return 1;
      if (tb == null) return -1;
      final byDate = tb.compareTo(ta);
      return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
    });
    return [for (final item in items) item.$2];
  }
}
