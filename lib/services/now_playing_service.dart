import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'title_sources.dart';
import 'update_service.dart';

/// Knows the song each station is playing.
///
/// Most stations that publish one send it inside the audio stream (ICY
/// `StreamTitle`); the player reads it and passes it to [setStreamTitle].
/// Others publish it at the address their own website uses, and are asked
/// while they play; `now_playing.json` lists those. For the rest the UI
/// shows nothing rather than a placeholder.
class NowPlayingService extends ChangeNotifier {
  NowPlayingService({http.Client? client, TitleSources? sources})
      : _client = client ?? http.Client(),
        _sources = sources ?? TitleSources.empty;

  static const String _file = 'now_playing.json';
  static const String _remoteFile =
      'https://raw.githubusercontent.com/BeliVukOF/BalkanRadio/main/$_file';
  static const String _cacheKey = 'title_sources';

  static const Duration _timeout = Duration(seconds: 8);
  static const Duration _pollInterval = Duration(seconds: 20);

  final http.Client _client;
  TitleSources _sources;
  final Map<String, String> _titles = {};
  final Set<String> _fetching = {};

  /// Starts with the list that came with the app or was stored last, then
  /// takes the current one from the repository.
  Future<void> loadSources() async {
    try {
      _use(await rootBundle.loadString(_file));
      final prefs = await SharedPreferences.getInstance();
      // An update can bring a newer list than the one stored before it.
      const key = '${_cacheKey}_${AppUpdate.currentVersionCode}';
      final stored = prefs.getString(key);
      if (stored != null) _use(stored);
      final res = await _client.get(Uri.parse(_remoteFile)).timeout(_timeout);
      if (res.statusCode != 200) return;
      final text = utf8.decode(res.bodyBytes);
      _use(text);
      await prefs.setString(key, text);
    } catch (error) {
      debugPrint('title sources: keeping the last list: $error');
    }
  }

  void _use(String text) {
    _sources = TitleSources.parse(text);
    if (_disposed) return;
    // The station that is playing may have a new address.
    final active = _activeStreamUrl;
    _activeStreamUrl = null;
    watch(active);
  }

  /// The title for [streamUrl], or null when none is known.
  String? titleFor(String streamUrl) => _titles[streamUrl];

  /// Sets a title without fetching it. Widget tests only.
  @visibleForTesting
  void debugSetTitle(String streamUrl, String title) =>
      _setTitle(streamUrl, title);

  /// True when the title comes from an address next to the stream.
  bool supportsTitle(String streamUrl) =>
      _sources.of(streamUrl)?.isPolled ?? false;

  void _setTitle(String streamUrl, String? title) {
    if (_titles[streamUrl] == title) return;
    if (title == null) {
      _titles.remove(streamUrl);
    } else {
      _titles[streamUrl] = title;
    }
    notifyListeners();
  }

  /// Takes the title the player found in the stream; null when it ended.
  void setStreamTitle(String streamUrl, String? raw) {
    final source = _sources.of(streamUrl);
    if (source != null && !source.isInStream) return;
    _setTitle(
      streamUrl,
      _sources.clean(raw, titleFirst: source?.titleFirst ?? false),
    );
  }

  Timer? _timer;
  String? _activeStreamUrl;
  bool _disposed = false;

  /// Starts polling [streamUrl] and stops the previous one.
  void watch(String? streamUrl) {
    if (_activeStreamUrl == streamUrl) return;
    _activeStreamUrl = streamUrl;
    _timer?.cancel();
    _timer = null;
    if (streamUrl == null || !supportsTitle(streamUrl)) return;
    // Whatever was on the last time this station played is over by now.
    _titles.remove(streamUrl);
    unawaited(_refresh(streamUrl));
    _timer = Timer.periodic(_pollInterval, (_) => _refresh(streamUrl));
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _client.close();
    super.dispose();
  }

  /// Asks for the title once. Null when the station is between songs or has
  /// no address to ask; throws when there is no usable answer.
  Future<String?> fetchTitleFor(String streamUrl) async {
    final source = _sources.of(streamUrl);
    if (source == null || !source.isPolled) return null;
    return _sources.clean(
      await source.fetch(_client, streamUrl),
      titleFirst: source.titleFirst,
    );
  }

  Future<void> _refresh(String streamUrl) async {
    // One request per station at a time: a slow endpoint must not pile up.
    if (!_fetching.add(streamUrl)) return;
    try {
      final title = await fetchTitleFor(streamUrl);
      if (!_disposed) _setTitle(streamUrl, title);
    } catch (error) {
      debugPrint('now-playing fetch failed for $streamUrl: $error');
    } finally {
      _fetching.remove(streamUrl);
    }
  }
}
