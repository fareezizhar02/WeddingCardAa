import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../controllers/auto_scroll_engine.dart';
import '../controllers/music_controller.dart';
import '../data/event_details.dart';
import '../theme/app_theme.dart';
import '../widgets/artboard.dart';
import '../widgets/auto_scroll_overlay.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/card_content.dart';
import '../widgets/common.dart';
import '../widgets/entrance_screen.dart';
import '../widgets/floating_music_button.dart';
import '../widgets/motion.dart';
import '../widgets/music_player_card.dart';
import '../widgets/parallax.dart';
import '../widgets/sheets/calendar_sheet.dart';
import '../widgets/sheets/contact_sheet.dart';
import '../widgets/sheets/location_sheet.dart';
import '../widgets/sheets/rsvp_sheet.dart';

/// The invitation: a sealed envelope that opens onto one long card.
class InvitationPage extends StatefulWidget {
  const InvitationPage({super.key, this.music});

  /// Replaces the real player in tests.
  final MusicController? music;

  @override
  State<InvitationPage> createState() => _InvitationPageState();
}

class _InvitationPageState extends State<InvitationPage> {
  late final _music = widget.music ?? MusicController();
  final _scroll = PageController();
  late final _engine = AutoScrollEngine(scrollController: _scroll);

  /// Nothing plays or moves while the guest is in another app or tab.
  late final AppLifecycleListener _lifecycle;

  bool _entered = false;
  bool _onMusicPage = false;

  Size? _size;

  /// The open sheet, if any. Never [NavItem.music], which is a page.
  NavItem? _panel;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _music.leave();
        _engine.leave();
      },
      onShow: () {
        _music.comeBack();
        _engine.comeBack();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _engine.reduceMotion = MediaQuery.disableAnimationsOf(context);
    _keepSection();
    // Loaded while the envelope is closed, so that the card opens complete.
    for (final name in const ['cover_back', 'cover', 'cover_flowers', 'cover_butterflies', 'vinyl', 'frame', 'plaque']) {
      precacheImage(AssetImage('assets/art/$name.webp'), context);
    }
    // Shown by the bottom bar's screens.
    const photo = EventDetails.songImage;
    for (final image in const [photo, 'assets/images/Waze.png', 'assets/images/GMaps.png']) {
      if (image != null) precacheImage(AssetImage(image), context);
    }
  }

  /// Keeps showing the same section when the phone is turned.
  void _keepSection() {
    final before = _size, now = _size = MediaQuery.sizeOf(context);
    if (before == null || before == now || !_scroll.hasClients) return;
    GlobalKey? showing;
    for (final key in _engine.keys.values) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= before.height / 2 && top + box.size.height > before.height / 2) {
        showing = key;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final box = showing?.currentContext?.findRenderObject();
      final top = box is RenderBox ? box.localToGlobal(Offset.zero).dy + _scroll.offset : 0.0;
      if ((top - _scroll.offset).abs() > 1) {
        _scroll.jumpTo(top.clamp(0, _scroll.position.maxScrollExtent));
      }
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _lifecycle.dispose();
    _engine.dispose();
    _scroll.dispose();
    _music.dispose();
    super.dispose();
  }

  void _enter() {
    setState(() => _entered = true);
    _engine.start();
  }

  void _showMusicPage(bool show) {
    if (show == _onMusicPage) return;
    show ? _engine.reset() : _engine.start();
    setState(() => _onMusicPage = show);
  }

  void _onNav(NavItem item) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (item == NavItem.music) {
      setState(() => _panel = null);
      _showMusicPage(!_onMusicPage);
    } else {
      setState(() => _panel = _panel == item ? null : item);
    }
  }

  void _closePanel() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _panel = null);
  }

  void _backToTop() {
    _engine.stopByUser();
    _scroll.animateToPage(0, duration: const Duration(milliseconds: 1200), curve: Curves.easeInOutCubic);
  }

  /// Shows the next (1) or previous (-1) screen of the card.
  void _step(int direction) {
    if (!_scroll.hasClients) return;
    _engine.stopByUser();
    final position = _scroll.position;
    final last = (position.maxScrollExtent / position.viewportDimension).round();
    final page = (_scroll.page!.round() + direction).clamp(0, last);
    if (_engine.reduceMotion) {
      _scroll.jumpToPage(page);
    } else {
      _scroll.animateToPage(page, duration: _stepDuration, curve: Curves.easeInOutCubic);
    }
  }

  static const _stepDuration = Duration(milliseconds: 700);
  Duration? _lastWheel;
  Duration? _lastStep;

  /// One turn of the mouse wheel shows one screen, however many events it
  /// sends. The doa box claims the wheel first while it can still scroll.
  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || context.isSideways) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      final now = event.timeStamp;
      final wheel = _lastWheel, step = _lastStep;
      _lastWheel = now;
      if (event.scrollDelta.dy.abs() < 10) return;
      if (step != null) {
        final since = now - step;
        if (since < _stepDuration) return;
        // Still the same turn, unless the guest keeps going for longer.
        if (since < _stepDuration * 2 && wheel != null && now - wheel < const Duration(milliseconds: 150)) {
          return;
        }
      }
      _lastStep = now;
      _step(event.scrollDelta.dy > 0 ? 1 : -1);
    });
  }

  /// The card's content gets no events while it slides, so this catches them.
  /// Otherwise they would reach the scroll view and break off the slide.
  void _onWheelWhileSliding(PointerSignalEvent event) {
    if (_scroll.hasClients && _scroll.position.isScrollingNotifier.value) {
      _onWheel(event);
    }
  }

  KeyEventResult _onCardKey(FocusNode node, KeyEvent event) {
    if (context.isSideways) return KeyEventResult.ignored;
    final direction = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.pageDown => 1,
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.pageUp => -1,
      // On a focused button, space presses it.
      LogicalKeyboardKey.space when node.hasPrimaryFocus => 1,
      _ => 0,
    };
    if (direction == 0) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _step(direction);
    return KeyEventResult.handled;
  }

  // ---------------------------------------------------------------------
  // The guest taking over: these end the auto-scroll tour.
  // ---------------------------------------------------------------------

  static final _scrollKeys = {LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.pageDown, LogicalKeyboardKey.pageUp, LogicalKeyboardKey.home, LogicalKeyboardKey.end, LogicalKeyboardKey.space};

  /// Pointers that started on a control which must not end the tour.
  final _safePointers = <int>{};
  final _pointerStarts = <int, Offset>{};

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent && _scrollKeys.contains(event.logicalKey)) {
      _engine.stopByUser();
    }
    return false;
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_safePointers.contains(event.pointer)) return;
    if (event.kind == PointerDeviceKind.mouse) {
      _engine.stopByUser();
    } else {
      _pointerStarts[event.pointer] = event.position;
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    final start = _pointerStarts[event.pointer];
    if (start == null || (event.position - start).dy.abs() <= kTouchSlop) {
      return;
    }
    _pointerStarts.remove(event.pointer);
    if (!_isReadingDoa(start)) _engine.stopByUser();
  }

  /// A touch that never moved is a tap, which also ends the tour.
  void _onPointerUp(PointerUpEvent event) {
    if (_pointerStarts.remove(event.pointer) != null) _engine.stopByUser();
    _safePointers.remove(event.pointer);
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _pointerStarts.remove(event.pointer);
    _safePointers.remove(event.pointer);
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent && event.scrollDelta.dy.abs() > 6 && !_isReadingDoa(event.position)) {
      _engine.stopByUser();
    }
  }

  void _onPanZoom(PointerPanZoomUpdateEvent event) {
    if (event.pan.dy.abs() > kTouchSlop && !_isReadingDoa(event.position)) {
      _engine.stopByUser();
    }
  }

  /// While paused at the doa, scrolling inside it keeps the resume button.
  bool _isReadingDoa(Offset position) {
    if (_engine.state != AutoScrollState.pausedDoa) return false;
    final box = _engine.doaBox.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize && box.size.contains(box.globalToLocal(position));
  }

  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _panel == null && !_onMusicPage,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) return;
      _panel != null ? _closePanel() : _showMusicPage(false);
    },
    child: Scaffold(
      // Sheets move above the keyboard themselves.
      resizeToAvoidBottomInset: false,
      body: Listener(
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: _onPointerUp,
        onPointerCancel: _onPointerCancel,
        onPointerSignal: _onPointerSignal,
        onPointerPanZoomUpdate: _onPanZoom,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_entered) _onMusicPage ? _musicPage(context) : _card(context) else EntranceScreen(onOpen: _music.begin, onEnter: _enter),
            if (_entered && !_onMusicPage) Listener(behavior: HitTestBehavior.translucent, onPointerSignal: _onWheelWhileSliding),
            // The music page has its own button.
            if (_entered && !_onMusicPage && EventDetails.musicAsset != null)
              Align(
                alignment: Alignment.bottomRight,
                child: Listener(
                  // Silencing the music must not end the tour.
                  onPointerDown: (event) => _safePointers.add(event.pointer),
                  child: FloatingMusicButton(music: _music),
                ),
              ),
            _backdrop(),
            ContactSheet(isOpen: _panel == NavItem.contact, onClose: _closePanel),
            RsvpSheet(isOpen: _panel == NavItem.rsvp, onClose: _closePanel),
            CalendarSheet(isOpen: _panel == NavItem.calendar, onClose: _closePanel),
            LocationSheet(isOpen: _panel == NavItem.location, onClose: _closePanel),
            if (_entered)
              Align(
                alignment: Alignment.bottomCenter,
                child: BottomNav(active: _panel ?? (_onMusicPage ? NavItem.music : null), onSelected: _onNav),
              ),
            if (_entered && !_onMusicPage && _panel == null)
              Align(
                alignment: Alignment.bottomCenter,
                child: Listener(
                  // Tapping the resume button must not end the tour.
                  onPointerDown: (event) => _safePointers.add(event.pointer),
                  child: AutoScrollOverlay(engine: _engine),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _card(BuildContext context) => FadeIn(
    key: const ValueKey('card'),
    duration: const Duration(milliseconds: 700),
    child: PrimaryScrollController(
      controller: _scroll,
      child: Focus(
        autofocus: true,
        onKeyEvent: _onCardKey,
        child: SingleChildScrollView(
          primary: true,
          // Every section fills the screen, and swiping goes one at a time.
          physics: context.isSideways ? null : const PageScrollPhysics(),
          child: Listener(
            onPointerSignal: _onWheel,
            behavior: HitTestBehavior.opaque,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: Artboard.width),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned.fill(child: DriftingPetals()),
                    CardContent(sectionKeys: _engine.keys, doaBoxKey: _engine.doaBox, onLeaveDoa: context.isSideways ? null : _step, onSaveDate: () => _onNav(NavItem.calendar), onRsvp: () => _onNav(NavItem.rsvp), onBackToTop: _backToTop),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _musicPage(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;
    // Beside the back button when the phone is sideways, otherwise below it.
    final padding = context.isSideways ? EdgeInsets.fromLTRB(132, safeTop + 16, 16, BottomNav.heightOf(context) + 16) : EdgeInsets.fromLTRB(16, safeTop + 68, 16, BottomNav.heightOf(context) + 16);
    return FadeIn(
      key: const ValueKey('music'),
      duration: const Duration(milliseconds: 400),
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final height = constraints.maxHeight - padding.vertical;
                return SingleChildScrollView(
                  primary: false,
                  padding: padding,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: height.clamp(0, double.infinity)),
                    child: Center(
                      child: MusicPlayerCard(music: _music, height: height),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: safeTop + 16,
            left: 16,
            child: PillButton(
              leading: const Icon(LucideIcons.arrowLeft, size: 16, color: AppColors.maroon),
              text: 'Kembali',
              onTap: () => _showMusicPage(false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _backdrop() => IgnorePointer(
    ignoring: _panel == null,
    child: GestureDetector(
      onTap: _closePanel,
      child: AnimatedOpacity(
        opacity: _panel == null ? 0 : 1,
        duration: const Duration(milliseconds: 300),
        child: const ColoredBox(color: Color(0x662A0A10)),
      ),
    ),
  );
}
