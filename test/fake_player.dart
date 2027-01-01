import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

/// Stands in for just_audio's player: same state rules, no sound.
class FakePlayer extends Fake implements AudioPlayer {
  final List<String> loads = [];
  final _events = StreamController<PlaybackEvent>.broadcast();
  final _playing = StreamController<bool>.broadcast();
  bool failLoads = false;
  int plays = 0;
  int _load = 0;

  @override
  double volume = 1;
  @override
  bool playing = false;
  @override
  ProcessingState processingState = ProcessingState.idle;
  @override
  Duration get position => Duration.zero;
  @override
  Duration get bufferedPosition => Duration.zero;
  @override
  Stream<PlaybackEvent> get playbackEventStream => _events.stream;
  @override
  Stream<bool> get playingStream => _playing.stream;

  @override
  IcyMetadata? icyMetadata;

  /// A title block inside the stream.
  void sendTitle(String title) {
    icyMetadata =
        IcyMetadata(info: IcyInfo(title: title, url: null), headers: null);
    emit(processingState);
  }

  void emit(ProcessingState state) {
    processingState = state;
    _events.add(PlaybackEvent(processingState: state));
  }

  void breakDown() => _events.addError(Exception('connection reset'));

  void _setPlaying(bool value) {
    playing = value;
    _playing.add(value);
  }

  /// What just_audio does when Android refuses audio focus.
  void refuseFocus() => _setPlaying(false);

  @override
  Future<Duration?> setUrl(String url,
      {Map<String, String>? headers,
      Duration? initialPosition,
      bool preload = true,
      dynamic tag}) async {
    final load = ++_load;
    loads.add('${url.split('/').last} at $volume');
    emit(ProcessingState.loading);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (load != _load) throw PlayerInterruptedException('interrupted');
    if (failLoads) throw PlayerException(404, 'not found');
    emit(ProcessingState.ready);
    return null;
  }

  @override
  Future<void> play() async {
    plays++;
    _setPlaying(true);
  }

  @override
  Future<void> pause() async {
    if (playing) _setPlaying(false);
  }

  @override
  Future<void> stop() async {
    _load++;
    icyMetadata = null;
    _setPlaying(false);
    emit(ProcessingState.idle);
  }

  @override
  Future<void> setVolume(double value) async => volume = value;
}
