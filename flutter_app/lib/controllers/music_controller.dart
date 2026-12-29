import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../data/event_details.dart';
import '../services/links.dart';

/// Background music, controlled by the vinyls on the cover and music page.
class MusicController extends ChangeNotifier {
  MusicController() {
    _subs = [
      _player.playingStream.listen((_) => notifyListeners()),
      _player.durationStream.listen((_) => notifyListeners()),
    ];
    _ready = _load();
  }

  final AudioPlayer _player = AudioPlayer();
  late final List<StreamSubscription<Object?>> _subs;
  late final Future<void> _ready;

  bool get isPlaying => _player.playing;
  Duration get duration => _player.duration ?? Duration.zero;
  Duration get position => _player.position;
  Stream<Duration> get positionStream => _player.positionStream;

  Future<void> _load() => _guard(() async {
    const asset = EventDetails.musicAsset;
    if (asset == null) return;
    await _player.setAsset(asset);
    await _player.setLoopMode(LoopMode.one);
  });

  /// Starts from the chosen part of the song when the card is opened.
  Future<void> begin() async {
    if (EventDetails.musicAsset == null) return;
    await _ready;
    await _guard(() => _player.seek(EventDetails.musicStart));
    _play();
  }

  void togglePlay() {
    if (EventDetails.musicAsset == null) {
      unawaited(openLink(EventDetails.songUrl));
    } else if (isPlaying) {
      unawaited(_guard(_player.pause));
    } else {
      _play();
    }
  }

  // play() only completes when playback stops, so it is not awaited.
  void _play() => unawaited(_guard(_player.play));

  /// Music is decorative: a failure must never break the invitation.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    unawaited(_guard(_player.dispose));
    super.dispose();
  }
}
