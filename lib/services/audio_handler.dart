import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/radio_station.dart';
import 'car_browse.dart';

/// Starts the platform media service. Falls back to a plain handler (playback
/// works, media notification does not) so the app can never be blocked by a
/// service that refuses to start.
Future<RadioAudioHandler> initAudioService() async {
  try {
    return await AudioService.init(
      builder: RadioAudioHandler.new,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.belivuk.balkan_radio.channel.audio',
        androidNotificationChannelName: 'Balkan Radio playback',
        androidNotificationOngoing: false,
        // Keeps the service in the foreground while paused, so resuming never
        // hits ForegroundServiceStartNotAllowedException on Android 12+.
        androidStopForegroundOnPause: false,
      ),
    ).timeout(const Duration(seconds: 8));
  } catch (error, stack) {
    debugPrint('AudioService unavailable, using local playback: $error\n$stack');
    return RadioAudioHandler();
  }
}

/// Why the last station is silent.
enum PlaybackProblem { notStarted, dropped }

/// Plays one live station at a time and fades it in and out.
///
/// What the listener asked for ([_wantsPlay]) and what the native player does
/// are kept apart: buttons and the notification follow the request at once,
/// the sound follows with a fade. Every new request takes a new [_request]
/// number, and whatever was still waiting for an older one gives up.
class RadioAudioHandler extends BaseAudioHandler {
  RadioAudioHandler({AudioPlayer? player})
      // Interruptions are handled here. just_audio would pause and resume the
      // player behind the fade's back.
      : _player = player ?? AudioPlayer(handleInterruptions: false) {
    _player.playbackEventStream.listen(
      (_) => _onPlayerEvent(),
      onError: (Object error, StackTrace _) {
        debugPrint('playback error: $error');
        _onDropped();
      },
    );
    // Android can refuse audio focus (during a call, for example). The player
    // then falls back to paused without being told to.
    _player.playingStream.listen((_) {
      if (_player.playing || !_wantsPlay || _opening) return;
      _request++;
      _wantsPlay = false;
      unawaited(_silence());
      _publish();
    });
    unawaited(_listenToSession());
  }

  static const Duration fadeInTime = Duration(seconds: 1);
  static const Duration fadeOutTime = Duration(milliseconds: 500);
  static const Duration _fadeStep = Duration(milliseconds: 25);
  static const Duration _openTimeout = Duration(seconds: 30);

  /// Waits between attempts to get a dropped stream back.
  static const List<Duration> _retryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 3),
    Duration(seconds: 6),
  ];

  final AudioPlayer _player;

  /// Set while the last attempt to play ended in silence.
  final ValueNotifier<PlaybackProblem?> error = ValueNotifier(null);

  /// Station list offered to the car (Android Auto); the provider keeps it
  /// in sync. Empty until stations load, which is fine: the car re-queries.
  List<RadioStation> browseStations = const [];

  /// Region names and button labels in the app's language. The provider sets
  /// them, because this class has no BuildContext to look them up with.
  String Function(String region) regionName = (region) => region;
  String stopLabel = 'Stop';
  String previousLabel = 'Previous station';
  String nextLabel = 'Next station';

  /// Plays the station this many places further. The provider sets it, because
  /// it knows the list the current station was picked from.
  Future<void> Function(int step)? onSkip;

  /// Told the raw title found in the stream of a station, and null once that
  /// stream is closed.
  void Function(String streamUrl, String? title)? onStreamTitle;
  String? _streamTitle;

  int _request = 0;
  bool _wantsPlay = false;

  /// True from the request until the stream is open, including retries.
  bool _opening = false;

  /// The stream the native player holds. Null once it has been silenced.
  String? _loadedUrl;
  bool _resumeAfterInterruption = false;
  int _retries = 0;

  /// Loudness from 0 to 1, before the curve in [_applyLevel].
  double _level = 0;
  Timer? _fade;
  Completer<void>? _fadeDone;

  /// The station that is playing, so a song change can re-publish the media
  /// item with the new title.
  RadioStation? _currentStation;

  /// The song currently shown in the notification, if any.
  String? _nowPlaying;

  /// Updates the song shown in the notification and on the lock screen.
  ///
  /// The platform only redraws the notification when the media item is
  /// published again.
  void setNowPlaying(RadioStation station, String? nowPlaying) {
    if (_currentStation?.streamUrl != station.streamUrl) return;
    if (_nowPlaying == nowPlaying) return;
    _nowPlaying = nowPlaying;
    _publishItem(station);
  }

  void _publishItem(RadioStation station) => mediaItem.add(carStationItem(
        station,
        nowPlaying: _nowPlaying,
        regionName: regionName,
      ));

  /// Off by default: the notification keeps the square stop button. When true
  /// the stop control is an X, in the notification and on the lock screen too.
  bool useStopX = false;

  /// The stop button of the notification.
  ///
  /// This must stay a *native* stop control: audio_service only adds
  /// controls without a custom action to the notification, so a
  /// `MediaControl.custom` would drop the stop button from the notification
  /// and the lock screen entirely.
  MediaControl get _stopControl => MediaControl(
        androidIcon: useStopX
            ? 'drawable/balkan_stop_x'
            : MediaControl.stop.androidIcon,
        label: stopLabel,
        action: MediaAction.stop,
      );

  /// Re-publishes the state so the notification redraws after a control
  /// change. Without it the old icon stays until some unrelated event.
  void refreshControls() => _publish();

  void _publish() => playbackState.add(PlaybackState(
        controls: [
          MediaControl(
            androidIcon: MediaControl.skipToPrevious.androidIcon,
            label: previousLabel,
            action: MediaAction.skipToPrevious,
          ),
          _wantsPlay ? MediaControl.pause : MediaControl.play,
          MediaControl(
            androidIcon: MediaControl.skipToNext.androidIcon,
            label: nextLabel,
            action: MediaAction.skipToNext,
          ),
          _stopControl,
        ],
        // Android allows three here; stop shows when the notification is open.
        androidCompactActionIndices: const [0, 1, 2],
        processingState: _publicState,
        playing: _wantsPlay,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
      ));

  /// "idle" tears down the service and its notification, so it is only
  /// published once nothing is selected and the sound has faded out. The
  /// player itself also goes idle between two stations and while paused.
  AudioProcessingState get _publicState {
    if (_opening) return AudioProcessingState.loading;
    if (_currentStation == null && _loadedUrl == null) {
      return AudioProcessingState.idle;
    }
    return _wantsPlay && _player.processingState == ProcessingState.buffering
        ? AudioProcessingState.buffering
        : AudioProcessingState.ready;
  }

  void _onPlayerEvent() {
    if (_player.processingState == ProcessingState.completed) {
      // A live stream has no end: the server closed the connection.
      _onDropped();
      return;
    }
    _readStreamTitle();
    _fadeInWhenAudible();
    _publish();
  }

  void _readStreamTitle() {
    final url = _loadedUrl;
    final title = _player.icyMetadata?.info?.title;
    // Until the stream is open, the player can still report the last one.
    if (_opening || url == null || title == null || title == _streamTitle) {
      return;
    }
    _streamTitle = title;
    onStreamTitle?.call(url, title);
  }

  void _fadeInWhenAudible() {
    if (!_wantsPlay || _opening || _level >= 1) return;
    if (_player.playing && _player.processingState == ProcessingState.ready) {
      if (_fade == null) unawaited(_fadeTo(1));
    } else {
      // Buffering: hold the level, so the fade is not spent on silence.
      _cancelFade();
    }
  }

  void _applyLevel() {
    // Squared, because loudness is not heard linearly: a straight ramp sounds
    // like a jump at the quiet end.
    unawaited(_player.setVolume(_level * _level).catchError((Object error) {
      debugPrint('volume change skipped: $error');
    }));
  }

  void _cancelFade() {
    _fade?.cancel();
    _fade = null;
    final done = _fadeDone;
    _fadeDone = null;
    done?.complete();
  }

  /// Moves the loudness from where it is now, so a fade that is reversed half
  /// way does not jump. Completes when it arrives or is replaced.
  Future<void> _fadeTo(double target) {
    _cancelFade();
    final from = _level;
    if (from == target) return Future<void>.value();
    final full = target > from ? fadeInTime : fadeOutTime;
    final done = _fadeDone = Completer<void>();
    _fade = Timer.periodic(_fadeStep, (timer) {
      // `tick` also counts steps the system skipped, so a busy phone gives a
      // coarser fade, not a longer one.
      final moved =
          timer.tick * _fadeStep.inMilliseconds / full.inMilliseconds;
      _level = target > from
          ? (from + moved).clamp(from, target)
          : (from - moved).clamp(target, from);
      _applyLevel();
      if (_level == target) _cancelFade();
    });
    return done.future;
  }

  /// Ends the sound now and closes the stream. Resuming opens it again, since
  /// a paused live stream would carry on with old audio.
  Future<void> _silence() async {
    _cancelFade();
    _level = 0;
    final url = _loadedUrl;
    _loadedUrl = null;
    if (url != null && _streamTitle != null) onStreamTitle?.call(url, null);
    _streamTitle = null;
    unawaited(_player.pause().catchError((_) {}));
    _applyLevel();
    await _player.stop();
  }

  /// True while the sound of [url] is still fading out.
  bool _isLeaving(String url) => !_wantsPlay && _loadedUrl == url && _level > 0;

  /// Returns false when another request replaced this one. Throws when the
  /// stream cannot be opened, so the UI can tell the listener.
  Future<bool> playStation(RadioStation station) async {
    final request = ++_request;
    final changedItem = _currentStation?.streamUrl != station.streamUrl ||
        mediaItem.value == null;
    final leaving = _isLeaving(station.streamUrl);
    error.value = null;
    _resumeAfterInterruption = false;
    _retries = 0;
    _wantsPlay = true;
    _currentStation = station;
    if (changedItem) {
      _nowPlaying = null;
      _publishItem(station);
    }
    if (leaving) {
      _cancelFade();
      _fadeInWhenAudible();
      _publish();
      return true;
    }
    _opening = true;
    _publish();
    if (_loadedUrl != null) await _fadeTo(0);
    if (request != _request) return false;
    try {
      return await _open(station, request);
    } catch (error) {
      if (request != _request) return false;
      _fail(PlaybackProblem.notStarted);
      rethrow;
    }
  }

  Future<bool> _open(RadioStation station, int request) async {
    await _silence();
    if (request != _request) return false;
    _loadedUrl = station.streamUrl;
    // 30 s, not 15: some ICY/HLS servers take that long on mobile data.
    await _player.setUrl(station.streamUrl).timeout(_openTimeout);
    if (request != _request) return false;
    // Not awaited: on a live stream play() only returns when it ends.
    unawaited(_player.play().catchError((Object error) {
      debugPrint('play failed: $error');
    }));
    _opening = false;
    _readStreamTitle();
    _fadeInWhenAudible();
    _publish();
    return true;
  }

  void _fail(PlaybackProblem problem) {
    _request++;
    _wantsPlay = false;
    _opening = false;
    error.value = problem;
    unawaited(_silence());
    _publish();
  }

  /// The stream stopped by itself. Phones change networks all the time, so it
  /// gets a few quiet attempts before the listener hears about it.
  void _onDropped() {
    // While opening, setUrl reports the error itself. While fading out, the
    // sound was about to end anyway.
    if (!_wantsPlay || _opening) return;
    unawaited(_reconnect());
  }

  Future<void> _reconnect() async {
    final request = ++_request;
    final station = _currentStation!;
    _opening = true;
    await _silence();
    while (request == _request) {
      if (_retries >= _retryDelays.length) {
        _fail(PlaybackProblem.dropped);
        return;
      }
      _publish();
      await Future<void>.delayed(_retryDelays[_retries++]);
      if (request != _request) return;
      try {
        await _open(station, request);
        // Playing for a while means the trouble is over.
        Timer(const Duration(seconds: 30), () {
          if (request == _request) _retries = 0;
        });
        return;
      } catch (error) {
        debugPrint('reconnect failed: $error');
      }
    }
  }

  Future<void> _listenToSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      session.becomingNoisyEventStream.listen((_) => onNoisy());
      session.interruptionEventStream.listen(onInterruption);
    } catch (error) {
      debugPrint('audio session unavailable: $error');
    }
  }

  /// Headphones were unplugged: no fade, or the speaker would play it.
  @visibleForTesting
  void onNoisy() => _cut();

  @visibleForTesting
  void onInterruption(AudioInterruptionEvent event) {
    // Android lowers the volume by itself for short sounds.
    if (event.type == AudioInterruptionType.duck) return;
    if (event.begin) {
      final resume = _wantsPlay && event.type == AudioInterruptionType.pause;
      _cut();
      _resumeAfterInterruption = resume;
    } else if (_resumeAfterInterruption) {
      unawaited(play());
    }
  }

  void _cut() {
    _resumeAfterInterruption = false;
    if (!_wantsPlay && _loadedUrl == null) return;
    _request++;
    _wantsPlay = false;
    _opening = false;
    unawaited(_silence());
    _publish();
    if (_currentStation == null) unawaited(super.stop());
  }

  @override
  Future<List<MediaItem>> getChildren(String parentMediaId,
      [Map<String, dynamic>? options]) async {
    if (parentMediaId == AudioService.recentRootId) {
      // "Recent" is what is playing now, so the car can resume it.
      final current = mediaItem.value;
      return current == null ? const [] : [current];
    }
    return carBrowseChildren(parentMediaId, browseStations,
        regionName: regionName);
  }

  /// Tapping a station in the car. Errors must not escape into the service.
  @override
  Future<void> playFromMediaId(String mediaId,
      [Map<String, dynamic>? extras]) async {
    for (final station in browseStations) {
      if (station.streamUrl != mediaId) continue;
      await _playQuietly(station);
      return;
    }
  }

  /// For callers that have nowhere to show an error; [error] still carries it.
  Future<void> _playQuietly(RadioStation station) async {
    try {
      await playStation(station);
    } catch (error) {
      debugPrint('playback failed: $error');
    }
  }

  @override
  Future<void> play() async {
    final station = _currentStation;
    if (station == null || _wantsPlay) return;
    await _playQuietly(station);
  }

  @override
  Future<void> skipToNext() => _skip(1);

  @override
  Future<void> skipToPrevious() => _skip(-1);

  Future<void> _skip(int step) async {
    // The buttons outlive a stop until the sound has faded out.
    if (_currentStation != null) await onSkip?.call(step);
  }

  @override
  Future<void> pause() async {
    _resumeAfterInterruption = false;
    if (!_wantsPlay) return;
    final request = ++_request;
    _wantsPlay = false;
    _opening = false;
    _publish();
    await _fadeTo(0);
    if (request == _request) await _silence();
  }

  @override
  Future<void> stop() async {
    final request = ++_request;
    _resumeAfterInterruption = false;
    _wantsPlay = false;
    _opening = false;
    error.value = null;
    _currentStation = null;
    _nowPlaying = null;
    // The app clears its player now; the service stays up for the fade.
    mediaItem.add(null);
    if (_loadedUrl != null) {
      _publish();
      await _fadeTo(0);
      if (request != _request) return;
      await _silence();
      if (request != _request) return;
    }
    await super.stop();
  }
}
