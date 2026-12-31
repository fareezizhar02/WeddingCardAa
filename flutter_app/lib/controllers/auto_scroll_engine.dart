import 'dart:async';

import 'package:flutter/widgets.dart';

enum AutoScrollState { idle, running, pausedDoa, stoppedUser, done }

/// The screens of the card after the cover, in order.
enum CardSection {
  countdown,
  calendar,
  invitation,
  aturCara,
  location,
  rsvp,
  dressCode,
  doa,
  responses,
  contact,
}

/// Guides the guest through the card, one screen at a time.
///
/// It waits after opening, visits each section, pauses at the doa until the
/// guest taps "Sambung Auto-scroll", then visits the wishes and ends at the contacts.
class AutoScrollEngine extends ChangeNotifier {
  AutoScrollEngine({
    required this.scrollController,
    this.startDelay = const Duration(milliseconds: 6500),
    this.resumeChipDelay = const Duration(seconds: 2),
  });

  final PageController scrollController;
  final Duration startDelay;
  final Duration resumeChipDelay;

  final Map<CardSection, GlobalKey> keys = {
    for (final section in CardSection.values)
      section: GlobalKey(debugLabel: section.name),
  };

  /// The doa box itself, inside its screen.
  final doaBox = GlobalKey(debugLabel: 'doaBox');

  /// Jump instead of animating, for guests who prefer reduced motion.
  bool reduceMotion = false;

  static const _tour = [
    (CardSection.countdown, Duration(seconds: 5)),
    (CardSection.calendar, Duration(seconds: 4)),
    (CardSection.invitation, Duration(seconds: 7)),
    (CardSection.aturCara, Duration(seconds: 4)),
    (CardSection.location, Duration(seconds: 4)),
    (CardSection.rsvp, Duration(seconds: 4)),
    (CardSection.dressCode, Duration(seconds: 4)),
    (CardSection.doa, Duration.zero),
    (CardSection.responses, Duration(seconds: 6)),
    (CardSection.contact, Duration.zero),
  ];

  AutoScrollState _state = AutoScrollState.idle;
  AutoScrollState get state => _state;

  bool _showResumeChip = false;
  bool get showResumeChip => _showResumeChip;

  Timer? _timer;
  Completer<void>? _pause;
  bool _animating = false;

  /// Place in [_tour], or -1 while waiting on the cover.
  int _step = -1;

  /// Whether the tour waits for the guest to come back to the card.
  bool _away = false;

  /// Bumped whenever an in-flight tour must stop.
  int _run = 0;

  /// Starts the tour. It counts as running while still waiting on the cover, so
  /// that the guest sees the label from the moment the card opens.
  void start() {
    _cancel();
    _set(AutoScrollState.running);
    _step = -1;
    _timer = Timer(startDelay, () => _visitFrom(0));
  }

  /// Returns to idle, for example when leaving the cover page.
  void reset() {
    _cancel();
    _set(AutoScrollState.idle);
  }

  /// Ends the tour, or stops it from starting, because the guest took over.
  void stopByUser() {
    if (_state != AutoScrollState.running &&
        _state != AutoScrollState.pausedDoa) {
      return;
    }
    _cancel();
    _set(AutoScrollState.stoppedUser);
  }

  void resumeFromDoa() {
    if (_state != AutoScrollState.pausedDoa) return;
    _cancel();
    _set(AutoScrollState.running);
    unawaited(_visitFrom(_step + 1));
  }

  /// Holds the tour while the card is not showing.
  void leave() {
    if (_state != AutoScrollState.running) return;
    _cancel();
    _away = true;
  }

  /// Carries on with the screen the guest left at.
  void comeBack() {
    if (!_away) return;
    _away = false;
    _step < 0 ? start() : unawaited(_visitFrom(_step));
  }

  Future<void> _visitFrom(int first) async {
    final run = _run;
    for (_step = first; _step < _tour.length; _step++) {
      final (section, pause) = _tour[_step];
      // Some screens are hidden when the couple has nothing to show there.
      if (keys[section]?.currentContext == null) continue;
      await _scrollTo(section);
      if (_isTall(section) && pause > Duration.zero) {
        // On a sideways phone: show the lower part too.
        if (!await _hold(pause, run)) return;
        await _scrollTo(section, end: true);
      }
      if (!await _hold(pause, run)) return;
      if (section == CardSection.doa) return _waitAtDoa();
    }
    _set(AutoScrollState.done);
  }

  void _waitAtDoa() {
    _set(AutoScrollState.pausedDoa);
    _timer = Timer(resumeChipDelay, () {
      _showResumeChip = true;
      notifyListeners();
    });
  }

  /// Waits for [pause], then reports whether [run] is still the current one.
  Future<bool> _hold(Duration pause, int run) async {
    if (run != _run) return false;
    if (pause > Duration.zero) {
      final completer = _pause = Completer<void>();
      _timer = Timer(pause, completer.complete);
      await completer.future;
    }
    return run == _run;
  }

  bool _isTall(CardSection section) {
    final box = keys[section]?.currentContext?.findRenderObject();
    return box is RenderBox &&
        scrollController.hasClients &&
        box.size.height > scrollController.position.viewportDimension + 40;
  }

  /// Brings the top of [section] to the top of the screen, or with [end] its
  /// bottom to the bottom.
  Future<void> _scrollTo(CardSection section, {bool end = false}) async {
    final box = keys[section]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !scrollController.hasClients) {
      return;
    }
    final position = scrollController.position;
    final top = box.localToGlobal(Offset.zero).dy + position.pixels;
    final target =
        (end ? top + box.size.height - position.viewportDimension : top).clamp(
          0.0,
          position.maxScrollExtent,
        );
    if (reduceMotion) {
      scrollController.jumpTo(target);
      return;
    }

    final run = _run;
    _animating = true;
    await scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOutCubic,
    );
    if (run == _run) _animating = false;
  }

  void _cancel() {
    _run++;
    _away = false;
    _timer?.cancel();
    _timer = null;
    // Release a waiting tour, so that it sees the new run and returns.
    final pause = _pause;
    _pause = null;
    if (pause != null && !pause.isCompleted) pause.complete();
    _showResumeChip = false;
    // Only interrupt our own animation: jumping would also kill a guest's drag.
    if (_animating && scrollController.hasClients) {
      scrollController.jumpTo(scrollController.offset);
    }
    _animating = false;
  }

  void _set(AutoScrollState value) {
    _state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _animating = false;
    _cancel();
    super.dispose();
  }
}
