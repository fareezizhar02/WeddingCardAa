import 'dart:async';

import 'package:flutter/widgets.dart';

enum AutoScrollState { idle, running, pausedDoa, stoppedUser, done }

enum CardSection {
  countdown,
  invitation,
  aturCara,
  location,
  rsvp,
  doa,
  responses,
  contact,
}

/// Guides the guest through the card, section by section.
///
/// It waits after opening, visits each section, pauses at the doa until the
/// guest taps "Sambung Auto-scroll", then visits the wishes and ends at the contacts.
class AutoScrollEngine extends ChangeNotifier {
  AutoScrollEngine({
    required this.scrollController,
    this.startDelay = const Duration(milliseconds: 6500),
    this.resumeChipDelay = const Duration(seconds: 2),
  });

  final ScrollController scrollController;
  final Duration startDelay;
  final Duration resumeChipDelay;

  final Map<CardSection, GlobalKey> keys = {
    for (final section in CardSection.values)
      section: GlobalKey(debugLabel: section.name),
  };

  /// Jump instead of animating, for guests who prefer reduced motion.
  bool reduceMotion = false;

  /// Space left above a section when it is scrolled to.
  static const _topMargin = 24.0;

  static const _tour = [
    (CardSection.countdown, Duration(seconds: 5)),
    (CardSection.invitation, Duration(seconds: 7)),
    (CardSection.aturCara, Duration(seconds: 4)),
    (CardSection.location, Duration(seconds: 4)),
    (CardSection.rsvp, Duration(seconds: 4)),
    (CardSection.doa, Duration.zero),
  ];

  AutoScrollState _state = AutoScrollState.idle;
  AutoScrollState get state => _state;

  bool _showResumeChip = false;
  bool get showResumeChip => _showResumeChip;

  Timer? _timer;
  Completer<void>? _pause;
  bool _animating = false;

  /// Bumped whenever an in-flight tour must stop.
  int _run = 0;

  void start() {
    _cancel();
    _set(AutoScrollState.idle);
    _timer = Timer(startDelay, _tourToDoa);
  }

  /// Returns to idle, for example when leaving the cover page.
  void reset() {
    _cancel();
    _set(AutoScrollState.idle);
  }

  /// Ends the tour, or stops it from starting, because the guest took over.
  void stopByUser() {
    final waitingToStart = _state == AutoScrollState.idle && _timer != null;
    if (!waitingToStart &&
        _state != AutoScrollState.running &&
        _state != AutoScrollState.pausedDoa) {
      return;
    }
    _cancel();
    _set(AutoScrollState.stoppedUser);
  }

  Future<void> resumeFromDoa() async {
    if (_state != AutoScrollState.pausedDoa) return;
    _cancel();
    final run = _run;
    _set(AutoScrollState.running);

    // Some cards have no wishes section.
    if (keys[CardSection.responses]?.currentContext != null) {
      await _scrollTo(CardSection.responses);
      if (!await _hold(const Duration(seconds: 6), run)) return;
    }
    await _scrollTo(CardSection.contact);
    if (run == _run) _set(AutoScrollState.done);
  }

  Future<void> _tourToDoa() async {
    final run = _run;
    _set(AutoScrollState.running);
    for (final (section, pause) in _tour) {
      await _scrollTo(section);
      if (!await _hold(pause, run)) return;
    }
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

  Future<void> _scrollTo(CardSection section) async {
    final center = section == CardSection.rsvp;
    final box = keys[section]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !scrollController.hasClients) {
      return;
    }
    final position = scrollController.position;
    // Through localToGlobal, as the artwork sections are scaled to the screen.
    final anchor = Offset(0, center ? box.size.height / 2 : 0);
    final y = box.localToGlobal(anchor).dy + position.pixels;
    final wanted = y - (center ? position.viewportDimension / 2 : _topMargin);
    final target = wanted.clamp(0.0, position.maxScrollExtent);

    final distance = (target - position.pixels).abs();
    if (distance < 2) return;
    if (reduceMotion) {
      scrollController.jumpTo(target);
      return;
    }

    final run = _run;
    final millis = (450 + distance * 0.35).clamp(650, 2000).round();
    _animating = true;
    await scrollController.animateTo(
      target,
      duration: Duration(milliseconds: millis),
      curve: Curves.easeInOutCubic,
    );
    if (run == _run) _animating = false;
  }

  void _cancel() {
    _run++;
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
