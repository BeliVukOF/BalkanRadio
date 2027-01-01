import 'dart:async';

import 'package:audio_service/audio_service.dart' show AudioProcessingState;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;

import '../data/region_preferences.dart';
import '../data/station_manager.dart';
import '../data/station_repository.dart';
import '../data/station_search.dart';
import '../l10n/app_locale.dart';
import '../l10n/app_localizations.dart';
import '../models/radio_station.dart';
import '../services/audio_handler.dart';
import '../services/car_browse.dart';
import '../services/now_playing_service.dart';
import '../ui/region_labels.dart';

/// The neighbour of [index] in a list of [length], wrapping around at the ends.
int stepStationIndex(int index, int step, int length) =>
    length == 0 ? -1 : ((index < 0 ? 0 : index) + step) % length;

class RadioProvider extends ChangeNotifier {
  /// Tests pass their own [audio]; the app starts the platform service.
  RadioProvider({RadioAudioHandler? audio}) : _audio = audio {
    _init();
  }

  final RegionPreferences prefs = RegionPreferences();
  final StationManager stationManager = StationManager();

  /// Fetches the current song title for the stations that publish
  /// one. Stations without a public title source are simply not in
  /// the map, and the player shows nothing for them instead of a
  /// placeholder.
  final NowPlayingService nowPlaying = NowPlayingService();

  final List<StreamSubscription<dynamic>> _subscriptions = [];
  final Completer<void> _audioReady = Completer<void>();
  RadioAudioHandler? _audio;
  List<RadioStation> _allStations = [];
  RadioStation? _currentStation;
  bool _isLoading = false;
  bool _disposed = false;
  Future<bool>? _loading;
  Timer? _sleepTimer;
  DateTime? _sleepDeadline;
  bool _sleepClosesApp = false;

  /// The list the current station was picked from: next and previous walk it,
  /// whatever the listener searches for afterwards.
  List<RadioStation> _queue = const [];
  String _searchQuery = '';

  List<RadioStation> get allStations => _allStations;
  RadioStation? get currentStation => _currentStation;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  bool get isPlaying => _audio?.playbackState.value.playing ?? false;

  PlaybackProblem? get playbackProblem => _audio?.error.value;

  /// The song currently playing, when the station publishes one.
  String? get nowPlayingTitle {
    final station = _currentStation;
    if (station == null) return null;
    return nowPlaying.titleFor(station.streamUrl);
  }

  /// Pushes the current song into the media notification and the lock
  /// screen, and redraws the app UI.
  void _pushNowPlayingToNotification() {
    final station = _currentStation;
    if (station != null) {
      _audio?.setNowPlaying(station, nowPlaying.titleFor(station.streamUrl));
    }
    _notify();
  }

  /// true while a sleep timer is armed.
  bool get sleepActive => _sleepDeadline != null;

  /// Time left on the armed sleep timer; null when none is set.
  Duration? get sleepRemaining {
    final deadline = _sleepDeadline;
    if (deadline == null) return null;
    final left = deadline.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  List<String> get availableRegions => StationManager.regions
      .map((r) => r[0].toUpperCase() + r.substring(1))
      .toList();
  List<String> get enabledRegions =>
      availableRegions.where(prefs.isRegionEnabled).toList();

  /// Asked to play, but no sound yet.
  bool get isConnecting =>
      isPlaying &&
      switch (_audio?.playbackState.value.processingState) {
        AudioProcessingState.loading || AudioProcessingState.buffering => true,
        _ => false,
      };

  /// 'classic' | 'modern' | 'cyber' | 'abstract'
  String get design => prefs.design;

  ThemeMode get themeMode => switch (prefs.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  /// null means "follow the system language".
  Locale? get locale {
    final code = prefs.appLanguage;
    if (code == 'system') return null;
    return code == 'sr' ? serbianLatin : Locale(code);
  }

  /// The notification, the lock screen and the car speak the app's language.
  void _translateAudio() {
    final l10n = lookupAppLocalizations(locale ??
        resolveSystemLocale(
          WidgetsBinding.instance.platformDispatcher.locales,
          appSupportedLocales,
        ));
    _audio?.regionName = (region) => regionLabel(l10n, region);
    _audio?.stopLabel = l10n.contentDescriptionStop;
    _audio?.previousLabel = l10n.contentDescriptionPreviousStation;
    _audio?.nextLabel = l10n.contentDescriptionNextStation;
    _audio?.refreshControls();
  }

  Future<void> _init() async {
    try {
      await RegionPreferences.init();
    } catch (error, stack) {
      // Unreadable preferences must not stop the app from opening, but they
      // must be visible: every settings toggle silently dies without storage.
      debugPrint('RegionPreferences.init failed: $error\n$stack');
    }

    unawaited(loadStations());
    unawaited(nowPlaying.loadSources());

    _audio ??= await initAudioService();

    // Push the stored settings, so the very first notification is right.
    _audio!.useStopX = prefs.useStopX;
    _audio!.onSkip = skip;
    _audio!.onStreamTitle = nowPlaying.setStreamTitle;
    _translateAudio();

    // Before the first item the stream holds null, which must not wipe the
    // station remembered from the last launch.
    _subscriptions.add(
        _audio!.mediaItem.skipWhile((item) => item == null).listen((item) {
      if (item != null) unawaited(prefs.setLastStation(item.id));
      _currentStation = item == null
          ? null
          : _allStations.firstWhere(
              (s) => s.streamUrl == item.id,
              orElse: () => RadioStation(
                // While a song is playing the station name sits in `artist`
                // and `title` carries the song, so prefer the artist here.
                name: item.artist == null || item.artist == appDisplayName
                    ? item.title
                    : item.artist!,
                streamUrl: item.id,
                region: item.album ?? '',
              ),
            );
      _notify();
    }));
    _subscriptions.add(_audio!.playbackState.listen((_) {
      // Also covers plays from the car, the notification and headphones.
      nowPlaying.watch(isPlaying ? _currentStation?.streamUrl : null);
      _notify();
    }));
    _audio!.error.addListener(_notify);
    nowPlaying.addListener(_pushNowPlayingToNotification);

    _notify();
    // Always completes, even when init above threw: playback calls must never
    // wait forever on a completer nobody finishes.
    if (!_audioReady.isCompleted) _audioReady.complete();
  }

  void _notify() {
    // Android Auto browses from the handler: keep its tree on the current list.
    _audio?.browseStations = _allStations;
    if (!_disposed) notifyListeners();
  }

  /// Shows the cached list straight away, then refreshes from the network.
  /// A region that fails keeps its previous entries: a partial fetch never
  /// shrinks the list or the cache. A second call joins the running one.
  Future<bool> loadStations() =>
      _loading ??= _loadStations().whenComplete(() => _loading = null);

  Future<bool> _loadStations() async {
    _isLoading = true;
    try {
      if (_allStations.isEmpty) {
        final cached = await stationManager.cachedStations();
        _allStations = cached != null && cached.isNotEmpty
            ? cached
            : StationRepository.allStations;
        _restoreLastStation();
      }
      _notify();

      var refreshed = false;
      try {
        final fetched = await stationManager.fetchStations();
        if (fetched.isNotEmpty) {
          _allStations = _merge(_allStations, fetched);
          unawaited(stationManager.saveToCache(_allStations));
          refreshed = fetched.length == StationManager.regions.length;
        }
      } catch (error) {
        debugPrint('station refresh failed: $error');
      }
      return refreshed;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Puts the station from the last launch in the player, silent, so one tap
  /// on play brings it back.
  void _restoreLastStation() {
    final url = prefs.lastStation;
    if (url == null || _currentStation != null) return;
    for (final station in _allStations) {
      if (station.streamUrl == url) _currentStation = station;
    }
  }

  /// Keeps every station whose region did not come back from the network.
  List<RadioStation> _merge(
    List<RadioStation> existing,
    Map<String, List<RadioStation>> fetched,
  ) {
    final fetchedNames = fetched.keys.toSet();
    final kept = existing.where((s) {
      final region = s.region.toLowerCase();
      return !fetchedNames.contains(region);
    });
    return [...fetched.values.expand((s) => s), ...kept];
  }

  List<RadioStation> getFilteredStations({
    String? region,
    bool isFavoritesOnly = false,
    bool useSearch = true,
  }) {
    var list = _allStations.toList();

    if (isFavoritesOnly) {
      // Favourites are chosen by the user, so they must not disappear when a
      // region is switched off.
      list = list.where((s) => prefs.isStationFavorite(s.streamUrl)).toList();
    } else {
      list = list.where((s) => prefs.isRegionEnabled(s.region)).toList();
      if (region != null && region.isNotEmpty) {
        list = list.where((s) => s.region == region).toList();
      }
    }

    final query = plainText(_searchQuery);
    if (useSearch && query.isNotEmpty) {
      list = list
          .where((s) =>
              plainText(s.name).contains(query) ||
              regionSearchWords(s.region).contains(query))
          .toList();
    }

    // Favourites on top, then everything else, each group alphabetical.
    list.sort((a, b) {
      final aFav = prefs.isStationFavorite(a.streamUrl);
      final bFav = prefs.isStationFavorite(b.streamUrl);
      if (aFav != bFav) return aFav ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return list;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _notify();
  }

  /// Sets the station the player shows, without touching audio.
  /// Widget tests only: the real flow goes through [playStation].
  @visibleForTesting
  void debugSetCurrentStation(RadioStation? station) {
    _currentStation = station;
    _notify();
  }

  /// Returns true once the station plays. Returns false when the stream did
  /// not open, which [playbackProblem] then explains, or when the listener
  /// picked something else in the meantime.
  Future<bool> playStation(
    RadioStation station, {
    List<RadioStation>? queue,
  }) async {
    if (queue != null) _queue = queue;
    _currentStation = station;
    _notify();

    await _audioReady.future;
    try {
      return await _audio!.playStation(station);
    } catch (error) {
      debugPrint('play failed: $error');
      return false;
    }
  }

  /// Plays the station [step] places further in the list the current one came
  /// from, and wraps around at the ends.
  Future<void> skip(int step) async {
    var stations = _queue;
    if (!stations.contains(_currentStation)) {
      stations = getFilteredStations(useSearch: false);
    }
    final index = stepStationIndex(
      stations.indexWhere((s) => s == _currentStation),
      step,
      stations.length,
    );
    if (index >= 0) await playStation(stations[index]);
  }

  /// While a station is still connecting this calls it off.
  Future<void> togglePlayPause() async {
    await _audioReady.future;
    final station = _currentStation;
    if (isPlaying) {
      await _audio!.pause();
    } else if (station != null) {
      await playStation(station);
    }
  }

  Future<void> stop() async {
    _currentStation = null;
    _notify();
    await _audioReady.future;
    await _audio!.stop();
  }

  /// Whether the armed timer also leaves the app when it fires.
  bool get sleepClosesApp => _sleepClosesApp;

  /// Remembers the choice made in the sheet, so reopening it shows it again.
  void setSleepCloseApp(bool value) {
    _sleepClosesApp = value;
    _notify();
  }

  /// Stops playback after [duration]; null cancels. With [closeApp] the app
  /// also leaves the UI when the timer fires. A real force-stop is not
  /// something an app can do to itself, so this is the honest version.
  /// A null [closeApp] keeps the previously chosen value.
  void setSleepTimer(Duration? duration, {bool? closeApp}) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepDeadline = null;
    if (closeApp != null) _sleepClosesApp = closeApp;

    if (duration != null) {
      _sleepDeadline = DateTime.now().add(duration);
      _sleepTimer = Timer(duration, () {
        _sleepTimer = null;
        _sleepDeadline = null;
        unawaited(_goToSleep());
      });
    }
    _notify();
  }

  Future<void> _goToSleep() async {
    try {
      // Leaving the app before the fade is over would cut the sound off.
      await stop().timeout(const Duration(seconds: 2));
    } on TimeoutException {
      debugPrint('stopping took too long');
    }
    if (_sleepClosesApp) await SystemNavigator.pop();
  }

  Future<void> toggleFavorite(RadioStation station) async {
    await prefs.toggleFavorite(station.streamUrl);
    _notify();
  }

  /// Returns false when the last enabled region would be switched off.
  Future<bool> setRegionEnabled(String region, bool enabled) async {
    final enabledRegions = this.enabledRegions;
    if (!enabled && enabledRegions.length <= 1 && enabledRegions.contains(region)) {
      return false;
    }
    await prefs.setRegionEnabled(region, enabled);
    _notify();
    return true;
  }

  Future<void> setPowerSavingEnabled(bool enabled) async {
    await prefs.setPowerSavingEnabled(enabled);
    _notify();
  }

  Future<void> setDesign(String value) async {
    await prefs.setDesign(value);
    _notify();
  }

  /// X instead of the square stop button. Passed to the audio handler so the
  /// media notification and the lock screen match the setting.
  bool get useStopX => prefs.useStopX;

  /// On by default: tapping a station opens the full-screen player.
  bool get autoOpenPlayer => prefs.autoOpenPlayer;

  Future<void> setAutoOpenPlayer(bool value) async {
    await prefs.setAutoOpenPlayer(value);
    _notify();
  }

  Future<void> setUseStopX(bool value) async {
    await prefs.setUseStopX(value);
    _audio?.useStopX = value;
    // Push the new control set to the notification now; without this the
    // media notification keeps the previous icon until playback changes.
    _audio?.refreshControls();
    _notify();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await prefs.setThemeMode(switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
    // The theme change rebuilds the player, and the notification is redrawn
    // from the handler's cached controls. Republish them so the stop button
    // (square or X) does not fall back to the default while the theme
    // changes.
    _audio?.refreshControls();
    _notify();
  }

  Future<void> setAppLanguage(String code) async {
    await prefs.setAppLanguage(code);
    _translateAudio();
    _notify();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _disposed = true;
    _audio?.error.removeListener(_notify);
    nowPlaying.removeListener(_pushNowPlayingToNotification);
    // Stops the polling timer; without this it keeps running after the
    // provider is gone.
    nowPlaying.dispose();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
