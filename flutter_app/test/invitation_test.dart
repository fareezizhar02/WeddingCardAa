import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_invitation/controllers/music_controller.dart';
import 'package:wedding_invitation/data/event_details.dart';
import 'package:wedding_invitation/models/rsvp_response.dart';
import 'package:wedding_invitation/pages/invitation_page.dart';
import 'package:wedding_invitation/pages/responses_page.dart';
import 'package:wedding_invitation/services/rsvp_service.dart';
import 'package:wedding_invitation/theme/app_theme.dart';
import 'package:wedding_invitation/widgets/motion.dart';
import 'package:wedding_invitation/widgets/sections/event_sections.dart';

class FakeMusic extends ChangeNotifier implements MusicController {
  @override
  bool isPlaying = false;
  @override
  Duration get duration => const Duration(minutes: 4);
  @override
  Duration get position => const Duration(minutes: 1);
  @override
  Stream<Duration> get positionStream => const Stream.empty();
  @override
  Future<void> begin() async => togglePlay();
  @override
  void togglePlay() {
    isPlaying = !isPlaying;
    notifyListeners();
  }
}

class FakeService extends RsvpService {
  final submitted = <Map<String, String>>[];
  bool fail = false;

  @override
  Future<List<RsvpResponse>> fetchResponses() async {
    if (fail) throw const RsvpException('Unable to connect to server');
    return [
      for (var i = 0; i < 30; i++)
        RsvpResponse(
          nama: 'Tetamu $i',
          ucapan: 'Selamat pengantin baru $i',
          kehadiran: i.isEven ? 'HADIR' : 'TIDAK HADIR',
          pax: 2,
        ),
    ];
  }

  @override
  Future<void> submit({
    required String nama,
    required String kehadiran,
    required String pax,
    required String ucapan,
  }) async {
    if (fail) throw Exception('offline');
    submitted.add({
      'nama': nama,
      'kehadiran': kehadiran,
      'pax': pax,
      'ucapan': ucapan,
    });
    submissions.value++;
  }
}

/// Advances in frames, as endless animations never settle.
Future<void> run(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Runs the app until [done], failing after a minute of app time.
Future<void> runUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 240; i++) {
    if (done()) return;
    await run(tester, 0.25);
  }
  fail('Not reached within a minute');
}

/// Finds a button by its spoken label, also while it is off screen.
Finder button(String label) =>
    find.byWidgetPredicate((w) => w is Tappable && w.label == label);

void main() {
  late FakeService service;
  late FakeMusic music;

  setUpAll(() async {
    // Real fonts, so that overflows are detected at true text widths.
    const fonts = {
      'Allura': ['Allura-Regular'],
      'ViaodaLibre': ['ViaodaLibre-Regular'],
      'PlayfairDisplay': ['PlayfairDisplay', 'PlayfairDisplay-Italic'],
      'Eczar': ['Eczar'],
      'Tinos': ['Tinos-Regular'],
      'OpenSans': ['OpenSans'],
      'Amiri': ['Amiri-Regular'],
    };
    for (final MapEntry(key: family, value: files) in fonts.entries) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
      }
      await loader.load();
    }
  });

  setUp(() {
    service = RsvpService.instance = FakeService();
    music = FakeMusic();
  });

  Future<void> open(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: InvitationPage(music: music),
      ),
    );
    await run(tester, 1.5);
    await tester.tap(find.bySemanticsLabel('Buka jemputan'));
    await run(tester, 3.7);
  }

  double offset(WidgetTester tester) =>
      Scrollable.of(tester.element(find.text('Counting'))).position.pixels;

  final resume = find.text('SAMBUNG AUTO-SCROLL');
  final running = find.text('AUTO-SCROLL');

  const sizes = {
    'small phone': Size(320, 568),
    'phone': Size(390, 844),
    'desktop': Size(1280, 800),
  };

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('full tour fits on a $name', (tester) async {
      await open(tester, size);
      expect(music.isPlaying, isTrue);
      expect(find.text('Ayie'), findsOneWidget);

      await run(tester, 6);
      expect(running, findsOneWidget);
      final heart = button('Buka borang RSVP');
      await runUntil(
        tester,
        () => (tester.getCenter(heart).dy - size.height / 2).abs() < 10,
      );
      await runUntil(tester, () => resume.evaluate().isNotEmpty);
      expect(resume, findsOneWidget);
      final atDoa = offset(tester);
      expect(tester.getTopLeft(find.text('Doa')).dy, closeTo(36, 12));

      await tester.tap(resume);
      await run(tester, 14);
      expect(offset(tester), greaterThan(atDoa));
      expect(running, findsNothing);

      await tester.ensureVisible(button('Kembali ke atas'));
      await tester.pump();
      await tester.tap(button('Kembali ke atas'));
      await run(tester, 2);
      expect(offset(tester), 0);
    });
  }

  testWidgets('the vinyl toggles the music and the heart saves the date', (
    tester,
  ) async {
    await open(tester, const Size(390, 844));
    await tester.tap(button('Hentikan muzik'));
    await run(tester, 0.3);
    expect(music.isPlaying, isFalse);
    expect(find.text('Play Music'), findsOneWidget);

    await tester.ensureVisible(button('Simpan tarikh'));
    await run(tester, 1);
    // Again, now that the section has finished sliding in.
    await tester.ensureVisible(button('Simpan tarikh'));
    await tester.pump();
    await tester.tap(button('Simpan tarikh'));
    await run(tester, 0.6);
    expect(find.text('Google Calendar'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tutup'));
    await run(tester, 0.6);
    expect(find.text('Google Calendar'), findsNothing);
  });

  for (final size in const [Size(320, 568), Size(390, 844), Size(1280, 800)]) {
    testWidgets('every bottom bar button works at ${size.width}', (
      tester,
    ) async {
      await open(tester, size);
      Future<void> press(String label) async {
        await tester.tap(button(label));
        await run(tester, 0.6);
      }

      for (final (label, content) in const [
        ('Hubungi', 'Wakil Keluarga'),
        ('RSVP', 'Hantar melalui WhatsApp'),
        ('Kalendar', 'Google Calendar'),
        ('Lokasi', 'Klik untuk arah tuju'),
      ]) {
        await press(label);
        expect(find.text(content), findsOneWidget);
        await press(label);
        expect(find.text(content), findsNothing);
      }

      await press('Muzik');
      expect(find.text('Lagu Kami'), findsOneWidget);
      expect(find.text('Ayie'), findsNothing);
      await press('Muzik');
      expect(find.text('Lagu Kami'), findsNothing);
      expect(find.text('Ayie'), findsOneWidget);
    });
  }

  testWidgets('the 20th is under Saturday', (tester) async {
    await open(tester, const Size(589, 1000));
    // 13 March is the Saturday one week earlier.
    expect(
      tester.getCenter(find.text('13')).dx,
      closeTo(tester.getCenter(find.text('Sat')).dx, 1),
    );
    expect(
      tester.getCenter(button('Simpan tarikh')).dx,
      closeTo(tester.getCenter(find.text('Sat')).dx, 1),
    );
  });

  testWidgets('the dress code section lists its colours', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SingleChildScrollView(
          child: DressCodeSection(
            colours: [
              DressColour('Silver', Color(0xFFB9BCC4)),
              DressColour('Gold', Color(0xFFB07A2A)),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Silver'), findsOneWidget);
    expect(find.text('Gold'), findsOneWidget);
  });

  testWidgets('dragging stops the tour', (tester) async {
    await open(tester, const Size(390, 844));
    await run(tester, 8);
    expect(running, findsOneWidget);
    final before = offset(tester);
    await tester.dragFrom(const Offset(195, 400), const Offset(0, -150));
    await run(tester, 0.5);
    expect(running, findsNothing);
    expect(offset(tester), greaterThan(before + 100));
    final stopped = offset(tester);
    await run(tester, 12);
    expect(offset(tester), stopped);
    expect(resume, findsNothing);
  });

  testWidgets(
    'reading the doa keeps the resume button, then the page scrolls',
    (tester) async {
      await open(tester, const Size(390, 844));
      await runUntil(tester, () => resume.evaluate().isNotEmpty);
      await run(tester, 1);
      final page = offset(tester);
      expect(find.text('SWIPE UNTUK BACA DOA'), findsOneWidget);
      await tester.dragFrom(const Offset(195, 300), const Offset(0, -150));
      await run(tester, 0.5);
      expect(resume, findsOneWidget);
      expect(offset(tester), page);
      for (var i = 0; i < 12; i++) {
        await tester.dragFrom(const Offset(195, 300), const Offset(0, -200));
        await run(tester, 0.3);
      }
      expect(offset(tester), greaterThan(page));
    },
  );

  testWidgets('RSVP validates, submits, then resets', (tester) async {
    await open(tester, const Size(390, 844));
    Future<void> openRsvp() async {
      await tester.ensureVisible(button('Buka borang RSVP'));
      await run(tester, 1);
      await tester.tap(button('Buka borang RSVP'));
    }

    await openRsvp();
    await run(tester, 0.6);

    Future<void> send() async {
      await tester.ensureVisible(find.text('Hantar melalui WhatsApp'));
      await tester.pump();
      await tester.tap(find.text('Hantar melalui WhatsApp'));
      await run(tester, 0.5);
    }

    await send();
    expect(find.text('Sila masukkan nama anda'), findsOneWidget);
    expect(find.text('Sila pilih kehadiran'), findsOneWidget);
    expect(service.submitted, isEmpty);

    await tester.enterText(find.byType(TextFormField).first, 'Ali');
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.pump();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await run(tester, 0.5);
    await tester.tap(find.text('Hadir').last);
    await run(tester, 0.5);
    await tester.ensureVisible(find.bySemanticsLabel('Tambah pax'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Tambah pax'));
    await run(tester, 0.3);

    service.fail = true;
    await send();
    expect(
      find.text('Maaf, terdapat masalah. Sila cuba lagi.'),
      findsOneWidget,
    );

    service.fail = false;
    await send();
    expect(service.submitted, [
      {'nama': 'Ali', 'kehadiran': 'HADIR', 'pax': '2', 'ucapan': ''},
    ]);
    expect(find.text('Terima Kasih!'), findsOneWidget);
    await run(tester, 6);
    expect(find.text('Terima Kasih!'), findsNothing);

    await openRsvp();
    await run(tester, 0.6);
    expect(find.text('Ali'), findsNothing);
    expect(find.bySemanticsLabel('Tambah pax'), findsNothing);
  });

  testWidgets('responses page shows totals, errors and retries', (
    tester,
  ) async {
    service.fail = true;
    await tester.pumpWidget(const MaterialApp(home: ResponsesPage()));
    await run(tester, 1);
    expect(find.text('Unable to connect to server'), findsOneWidget);

    service.fail = false;
    await tester.tap(find.bySemanticsLabel('Cuba Lagi'));
    await run(tester, 1);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('Ucapan'), findsOneWidget);
  });
}
