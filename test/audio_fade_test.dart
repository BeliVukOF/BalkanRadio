import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:balkan_radio/models/radio_station.dart';
import 'package:balkan_radio/services/audio_handler.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' show ProcessingState;

import 'fake_player.dart';

const _a = RadioStation(name: 'A', streamUrl: 'https://x/a', region: 'Serbia');
const _b = RadioStation(name: 'B', streamUrl: 'https://x/b', region: 'Serbia');
const _c = RadioStation(name: 'C', streamUrl: 'https://x/c', region: 'Greece');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakePlayer player;

  setUp(() {
    player = FakePlayer();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.audio_session'),
      (call) async => null,
    );
  });

  /// Runs [body] on a fake clock, with every published state recorded.
  void run(
    void Function(FakeAsync async, RadioAudioHandler radio,
            List<PlaybackState> states)
        body,
  ) =>
      fakeAsync((async) {
        final radio = RadioAudioHandler(player: player);
        final states = <PlaybackState>[];
        radio.playbackState.listen(states.add);
        async.flushMicrotasks();
        body(async, radio, states);
      });

  void playing(FakeAsync async, RadioAudioHandler radio,
      [RadioStation station = _a]) {
    unawaited(radio.playStation(station));
    async.elapse(const Duration(seconds: 3));
    expect(player.volume, 1);
    expect(player.playing, isTrue);
  }

  void ms(FakeAsync async, int value) =>
      async.elapse(Duration(milliseconds: value));

  test('a station opens silent and rises to full volume', () {
    run((async, radio, _) {
      unawaited(radio.playStation(_a));
      ms(async, 50);
      expect(player.loads, ['a at 0.0']);
      ms(async, 550);
      expect(player.volume, inExclusiveRange(0.1, 0.5));
      ms(async, 700);
      expect(player.volume, 1);
    });
  });

  test('pause changes the button at once and the sound follows', () {
    run((async, radio, _) {
      playing(async, radio);
      unawaited(radio.pause());
      async.flushMicrotasks();
      expect(radio.playbackState.value.playing, isFalse);
      expect(player.playing, isTrue);
      ms(async, 250);
      expect(player.volume, inExclusiveRange(0.1, 0.5));
      expect(player.playing, isTrue);
      ms(async, 300);
      expect(player.volume, 0);
      expect(player.playing, isFalse);
      expect(radio.playbackState.value.processingState,
          AudioProcessingState.ready);
    });
  });

  test('play during a fade-out turns it around without reconnecting', () {
    run((async, radio, _) {
      playing(async, radio);
      unawaited(radio.pause());
      ms(async, 250);
      final low = player.volume;
      unawaited(radio.play());
      ms(async, 50);
      expect(player.volume, greaterThanOrEqualTo(low));
      ms(async, 1000);
      expect(player.volume, 1);
      expect(player.loads, hasLength(1));
      expect(radio.playbackState.value.playing, isTrue);
    });
  });

  test('play after a pause reconnects, so the radio is live', () {
    run((async, radio, _) {
      playing(async, radio);
      unawaited(radio.pause());
      ms(async, 2000);
      unawaited(radio.play());
      ms(async, 2000);
      expect(player.loads, hasLength(2));
      expect(player.volume, 1);
    });
  });

  test('switching fades the old station out first and keeps the notification',
      () {
    run((async, radio, states) {
      playing(async, radio);
      states.clear();
      unawaited(radio.playStation(_b));
      ms(async, 250);
      expect(player.loads, hasLength(1));
      expect(radio.mediaItem.value!.title, 'B');
      ms(async, 2000);
      expect(player.loads.last, 'b at 0.0');
      expect(player.volume, 1);
      expect(states.map((s) => s.processingState),
          isNot(contains(AudioProcessingState.idle)));
    });
  });

  test('quick switching only opens the last station', () {
    run((async, radio, _) {
      playing(async, radio);
      bool? second;
      unawaited(radio.playStation(_b).then((ok) => second = ok));
      ms(async, 100);
      unawaited(radio.playStation(_c));
      ms(async, 3000);
      expect(player.loads, hasLength(2));
      expect(player.loads.last, startsWith('c'));
      expect(second, isFalse);
    });
  });

  test('stop fades, then ends the service', () {
    run((async, radio, _) {
      playing(async, radio);
      unawaited(radio.stop());
      async.flushMicrotasks();
      expect(radio.mediaItem.value, isNull);
      expect(radio.playbackState.value.processingState,
          AudioProcessingState.ready);
      ms(async, 600);
      expect(player.playing, isFalse);
      expect(radio.playbackState.value.processingState,
          AudioProcessingState.idle);
    });
  });

  test('a station started during a stop survives it', () {
    run((async, radio, _) {
      playing(async, radio);
      unawaited(radio.stop());
      ms(async, 200);
      unawaited(radio.playStation(_b));
      ms(async, 3000);
      expect(radio.mediaItem.value!.title, 'B');
      expect(radio.playbackState.value.playing, isTrue);
      expect(player.volume, 1);
    });
  });

  test('pause and stop while connecting keep it silent', () {
    for (final cancel in [
      (RadioAudioHandler radio) => radio.pause(),
      (RadioAudioHandler radio) => radio.stop(),
    ]) {
      run((async, radio, _) {
        unawaited(radio.playStation(_a));
        ms(async, 50);
        unawaited(cancel(radio));
        ms(async, 3000);
        expect(player.plays, 0);
        expect(radio.playbackState.value.playing, isFalse);
      });
    }
  });

  test('unplugged headphones cut the sound without a fade', () {
    run((async, radio, _) {
      playing(async, radio);
      unawaited(radio.pause());
      ms(async, 100);
      radio.onNoisy();
      async.flushMicrotasks();
      expect(player.playing, isFalse);
      expect(radio.playbackState.value.playing, isFalse);
    });
  });

  test('a call pauses the radio and brings it back, unless the user paused',
      () {
    run((async, radio, _) {
      playing(async, radio);
      radio.onInterruption(
          AudioInterruptionEvent(true, AudioInterruptionType.pause));
      async.flushMicrotasks();
      expect(radio.playbackState.value.playing, isFalse);
      ms(async, 5000);
      radio.onInterruption(
          AudioInterruptionEvent(false, AudioInterruptionType.pause));
      ms(async, 2000);
      expect(player.volume, 1);

      radio.onInterruption(
          AudioInterruptionEvent(true, AudioInterruptionType.pause));
      unawaited(radio.pause());
      ms(async, 1000);
      radio.onInterruption(
          AudioInterruptionEvent(false, AudioInterruptionType.pause));
      ms(async, 2000);
      expect(radio.playbackState.value.playing, isFalse);
    });
  });

  test('another app taking over does not resume the radio', () {
    run((async, radio, _) {
      playing(async, radio);
      radio.onInterruption(
          AudioInterruptionEvent(true, AudioInterruptionType.unknown));
      radio.onInterruption(
          AudioInterruptionEvent(false, AudioInterruptionType.unknown));
      ms(async, 2000);
      expect(radio.playbackState.value.playing, isFalse);
    });
  });

  test('a dropped stream reconnects by itself', () {
    run((async, radio, _) {
      playing(async, radio);
      player.emit(ProcessingState.completed);
      ms(async, 100);
      expect(radio.playbackState.value.processingState,
          AudioProcessingState.loading);
      ms(async, 4000);
      expect(player.loads, hasLength(2));
      expect(player.volume, 1);
      expect(radio.error.value, isNull);
    });
  });

  test('a stream that stays down is reported, and play tries again', () {
    run((async, radio, _) {
      playing(async, radio);
      player.failLoads = true;
      player.breakDown();
      ms(async, 30000);
      expect(player.loads, hasLength(4));
      expect(radio.error.value, PlaybackProblem.dropped);
      expect(radio.playbackState.value.playing, isFalse);
      expect(radio.mediaItem.value!.title, 'A');

      player.failLoads = false;
      unawaited(radio.play());
      ms(async, 2000);
      expect(radio.error.value, isNull);
      expect(player.volume, 1);
    });
  });

  test('a station that does not start stays selected', () {
    run((async, radio, _) {
      player.failLoads = true;
      Object? thrown;
      unawaited(radio
          .playStation(_a)
          .then<void>((_) {}, onError: (Object e) => thrown = e));
      ms(async, 1000);
      expect(thrown, isNotNull);
      expect(radio.error.value, PlaybackProblem.notStarted);
      expect(radio.mediaItem.value!.title, 'A');
    });
  });

  test('buffering holds the fade until there is sound again', () {
    run((async, radio, _) {
      unawaited(radio.playStation(_a));
      ms(async, 400);
      player.emit(ProcessingState.buffering);
      ms(async, 50);
      final held = player.volume;
      ms(async, 3000);
      expect(player.volume, held);
      expect(held, lessThan(1));
      player.emit(ProcessingState.ready);
      ms(async, 1100);
      expect(player.volume, 1);
    });
  });

  test('when Android refuses the sound, the button goes back to play', () {
    run((async, radio, _) {
      playing(async, radio);
      player.refuseFocus();
      async.flushMicrotasks();
      expect(radio.playbackState.value.playing, isFalse);
    });
  });
}
