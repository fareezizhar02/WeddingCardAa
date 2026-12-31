import 'package:flutter/gestures.dart';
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
import 'package:wedding_invitation/widgets/artboard.dart';
import 'package:wedding_invitation/widgets/bottom_nav.dart';
import 'package:wedding_invitation/widgets/motion.dart';
import 'package:wedding_invitation/widgets/screen_deco.dart';
import 'package:wedding_invitation/widgets/sections/doa_section.dart';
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

  bool away = false;
  @override
  void leave() => away = true;
  @override
  void comeBack() => away = false;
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

/// The card's scroll controller.
PageController pages(WidgetTester tester) =>
    Scrollable.of(tester.element(find.text('Counting'))).widget.controller!
        as PageController;

/// Goes to the screen of the card that holds [finder].
Future<void> show(WidgetTester tester, Finder finder) async {
  final controller = pages(tester);
  // The sections move at their own speed, so go by the screen around them.
  final screen = find.ancestor(of: finder, matching: find.byType(ScreenDeco));
  final y =
      tester.getCenter(screen.evaluate().isEmpty ? finder : screen).dy +
      controller.offset;
  controller.jumpToPage(y ~/ controller.position.viewportDimension);
  await run(tester, 1.2);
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
      // The label shows on the cover already, before anything moves.
      expect(offset(tester), 0);
      expect(running, findsOneWidget);

      await run(tester, 6);
      expect(running, findsOneWidget);
      // Every screen is visited, one by one, and shown exactly.
      final visited = <double>[];
      await runUntil(tester, () {
        final page = offset(tester) / size.height;
        final still = !pages(tester).position.isScrollingNotifier.value;
        if (still && (visited.isEmpty || visited.last != page)) {
          visited.add(page);
        }
        return resume.evaluate().isNotEmpty;
      });
      if (visited.first == 0) visited.removeAt(0);
      expect(visited, [1, 2, 3, 4, 5, 6, 7]);
      expect(resume, findsOneWidget);
      expect(
        tester
            .getRect(button('Sambung auto-scroll'))
            .overlaps(tester.getRect(button('Senyapkan muzik'))),
        isFalse,
      );
      final atDoa = offset(tester);
      expect(tester.getRect(find.byType(DoaSection)).top, greaterThan(0));

      await tester.tap(resume);
      await run(tester, 14);
      expect(offset(tester), greaterThan(atDoa));
      expect(running, findsNothing);
      expect(offset(tester), pages(tester).position.maxScrollExtent);

      // Nothing hides behind the bottom bar or runs into the next screen.
      final bar = tester.getRect(find.byType(BottomNav));
      final last = offset(tester);
      var checked = 0;
      for (var y = 0.0; y <= last; y += size.height) {
        pages(tester).jumpTo(y);
        await tester.pump();
        for (final board in find.byType(Artboard).evaluate()) {
          final box = board.renderObject! as RenderBox;
          final top = box.localToGlobal(Offset.zero).dy;
          final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
          if (bottom <= 0 || top >= size.height) continue;
          expect(top, greaterThanOrEqualTo(0));
          expect(bottom, lessThanOrEqualTo(bar.top));
          checked++;
        }
      }
      expect(checked, find.byType(Artboard).evaluate().length);

      // The credit ends the card, clear of the contacts and the bar.
      final credit = tester.getRect(find.text('Direka oleh FareeZanis'));
      expect(credit.bottom, inInclusiveRange(bar.top - 20, bar.top));
      expect(
        credit.top,
        greaterThan(tester.getRect(find.text(EventDetails.hashtag)).bottom),
      );
      expect(
        credit.overlaps(tester.getRect(button('Senyapkan muzik'))),
        isFalse,
      );

      await tester.tap(button('Kembali ke atas'));
      await run(tester, 2);
      expect(offset(tester), 0);
    });
  }

  testWidgets(
    'the floating button silences the music and the heart saves the date',
    (tester) async {
      await open(tester, const Size(390, 844));
      await run(tester, 8);
      expect(running, findsOneWidget);
      await tester.tap(button('Senyapkan muzik'));
      await run(tester, 0.3);
      expect(music.isPlaying, isFalse);
      expect(running, findsOneWidget, reason: 'the tour goes on');
      await tester.tap(button('Bunyikan muzik'));
      await run(tester, 0.3);
      expect(music.isPlaying, isTrue);

      await show(tester, button('Simpan tarikh'));
      await tester.tap(button('Simpan tarikh'));
      await run(tester, 0.6);
      expect(find.text('Google Calendar'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Tutup'));
      await run(tester, 0.6);
      expect(find.text('Google Calendar'), findsNothing);
    },
  );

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
        ('RSVP', 'Hantar RSVP'),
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

  const phones = [
    Size(280, 653),
    Size(320, 480),
    Size(360, 640),
    Size(360, 800),
    Size(375, 667),
    Size(393, 852),
    Size(430, 932),
    Size(673, 841),
    Size(568, 320),
    Size(667, 375),
    Size(932, 430),
  ];
  for (final size in phones) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('fits ${size.width}x${size.height}, text x$textScale', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await open(tester, size);
        final bar = tester.getRect(find.byType(BottomNav));

        // On an upright phone, the doa and the music button stay apart.
        if (size.height > size.width) {
          await show(tester, find.byType(DoaSection));
          expect(
            tester
                .getRect(find.byType(DoaSection))
                .overlaps(tester.getRect(button('Senyapkan muzik'))),
            isFalse,
          );
        }
        for (final label in ['Hubungi', 'RSVP', 'Kalendar', 'Lokasi']) {
          await tester.tap(button(label));
          await run(tester, 0.6);
          final close = tester.getRect(find.bySemanticsLabel('Tutup'));
          expect(close.top, greaterThanOrEqualTo(0));
          expect(close.right, lessThanOrEqualTo(size.width));
          await tester.tap(button(label));
          await run(tester, 0.6);
        }
        await tester.tap(button('Muzik'));
        await run(tester, 0.6);
        if (textScale == 1) {
          expect(
            tester.getRect(button('Jeda')).bottom,
            lessThanOrEqualTo(bar.top),
          );
        }
      });
    }
  }

  testWidgets('turning the phone keeps the section and the tour works', (
    tester,
  ) async {
    await open(tester, const Size(390, 844));
    await show(tester, find.byType(InvitationSection));
    double top() => tester.getTopLeft(find.byType(InvitationSection)).dy;
    tester.view.physicalSize = const Size(844, 390);
    await run(tester, 1);
    expect(top(), inInclusiveRange(0, 60));
    expect(
      tester.getSize(find.byType(InvitationSection)).width,
      greaterThan(400),
      reason: 'large enough to read',
    );
    tester.view.physicalSize = const Size(390, 844);
    await run(tester, 1);
    expect(offset(tester), 3 * 844);
  });

  testWidgets('the tour reaches the doa on a sideways phone', (tester) async {
    await open(tester, const Size(844, 390));
    for (var i = 0; i < 400 && resume.evaluate().isEmpty; i++) {
      await run(tester, 0.25);
    }
    expect(resume, findsOneWidget);
    final box = tester.getRect(find.byType(DoaSection));
    expect(box.top, greaterThanOrEqualTo(0));
    expect(box.top, lessThan(100));
  });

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
    await tester.flingFrom(const Offset(195, 400), const Offset(0, -150), 900);
    await run(tester, 1.5);
    expect(running, findsNothing);
    expect(offset(tester), before + 844, reason: 'exactly one screen');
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
        if (offset(tester) != page) break;
        await tester.dragFrom(const Offset(195, 300), const Offset(0, -200));
        await run(tester, 1);
      }
      expect(offset(tester), page + 844, reason: 'exactly one screen');
    },
  );

  testWidgets('the wheel and the keyboard go one screen at a time', (
    tester,
  ) async {
    await open(tester, const Size(1280, 800));
    var time = const Duration(seconds: 10);
    Future<void> wheel(double dy, {int events = 1}) async {
      for (var i = 0; i < events; i++) {
        time += const Duration(milliseconds: 16);
        await tester.sendEventToBinding(
          PointerScrollEvent(
            timeStamp: time,
            position: const Offset(640, 300),
            scrollDelta: Offset(0, dy),
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      time += const Duration(seconds: 1);
      await run(tester, 1);
    }

    await wheel(100);
    expect(offset(tester), 800);
    await wheel(40, events: 30);
    expect(offset(tester), 1600);
    await wheel(-100);
    expect(offset(tester), 800);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await run(tester, 1);
    expect(offset(tester), 1600);

    // Turning the phone or window keeps the same screen.
    tester.view.physicalSize = const Size(800, 1000);
    await run(tester, 1);
    expect(offset(tester), 2000);
  });

  testWidgets('music and tour wait while the card is not showing', (
    tester,
  ) async {
    void go(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);
    void leave() => go(const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    void comeBack() => go(const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    const height = 844.0;
    await open(tester, const Size(390, height));

    // On the cover.
    leave();
    expect(music.away, isTrue);
    await run(tester, 20);
    expect(offset(tester), 0);
    comeBack();
    expect(music.away, isFalse);
    await run(tester, 8);
    expect(offset(tester), height);

    // On a section: it carries on from there.
    leave();
    await run(tester, 20);
    expect(offset(tester), height);
    comeBack();
    await run(tester, 7);
    expect(offset(tester), height * 2);

    // A guest who stopped the tour is not moved on return.
    await tester.tapAt(const Offset(20, 300));
    leave();
    await run(tester, 1);
    comeBack();
    await run(tester, 12);
    expect(offset(tester), height * 2);
  });

  testWidgets('tapping any part of the RSVP envelope opens the form', (
    tester,
  ) async {
    await open(tester, const Size(390, 844));
    final envelope = button('Buka borang RSVP');
    await show(tester, envelope);
    final area = tester.getRect(envelope);
    for (final spot in [
      tester.getCenter(find.text('DI SINI')),
      // The seal, a corner of the envelope and the words below it.
      area.topLeft + Offset(area.width * 0.5, area.height * 0.57),
      area.topLeft + Offset(area.width * 0.27, area.height * 0.75),
      tester.getCenter(find.text('Sila sahkan kehadiran anda')),
    ]) {
      await tester.tapAt(spot);
      await run(tester, 0.6);
      expect(find.text('Hantar RSVP'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Tutup'));
      await run(tester, 0.6);
      expect(find.text('Hantar RSVP'), findsNothing);
    }
  });

  testWidgets('RSVP validates, submits, then resets', (tester) async {
    await open(tester, const Size(390, 844));
    Future<void> openRsvp() async {
      await show(tester, button('Buka borang RSVP'));
      await tester.tap(button('Buka borang RSVP'));
    }

    await openRsvp();
    await run(tester, 0.6);

    Future<void> send() async {
      await tester.ensureVisible(find.text('Hantar RSVP'));
      await tester.pump();
      await tester.tap(find.text('Hantar RSVP'));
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
