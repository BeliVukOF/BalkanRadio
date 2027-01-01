import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// All user settings. Reads fall back to defaults until storage answers, and
/// every write retries the platform channel: on a cold start the very first
/// call can fail before the plugin is attached, which used to leave every
/// toggle and star silently dead for the whole session.
class RegionPreferences {
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> ready() async {
    final cached = _prefs;
    if (cached != null) return cached;
    final prefs = _prefs = await SharedPreferences.getInstance();
    _followMovedStations(prefs);
    return prefs;
  }

  /// Stations that were listed twice, and the address that stayed.
  static const _moved = {
    // "Pink Rock" was Rock Radio on its former owner's server.
    'https://edge9.pink.rs/rockstream':
        'https://streaming.tdiradio.com/rockradio.mp3',
  };

  /// Favorites and the last station are stored by address, so they would
  /// vanish together with the old one.
  static void _followMovedStations(SharedPreferences prefs) {
    final favorites = prefs.getStringList('favorites') ?? const [];
    if (favorites.any(_moved.containsKey)) {
      unawaited(prefs.setStringList('favorites',
          {for (final url in favorites) _moved[url] ?? url}.toList()));
    }
    final last = _moved[prefs.getString('last_station')];
    if (last != null) unawaited(prefs.setString('last_station', last));
  }

  static Future<void> init() async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        await ready();
        return;
      } catch (_) {
        await Future<void>.delayed(Duration(milliseconds: 250 * (attempt + 1)));
      }
    }
  }

  bool isRegionEnabled(String region) => _prefs?.getBool(region) ?? true;

  Future<void> setRegionEnabled(String region, bool enabled) async {
    await (await ready()).setBool(region, enabled);
  }

  bool get isPowerSavingEnabled => _prefs?.getBool('power_saving') ?? false;

  Future<void> setPowerSavingEnabled(bool value) async {
    await (await ready()).setBool('power_saving', value);
  }

  /// 'system' | 'light' | 'dark'
  String get themeMode => _prefs?.getString('theme_mode') ?? 'system';

  Future<void> setThemeMode(String value) async {
    await (await ready()).setString('theme_mode', value);
  }

  /// 'system' or a language code such as 'sr'.
  String get appLanguage => _prefs?.getString('app_language') ?? 'system';

  Future<void> setAppLanguage(String value) async {
    await (await ready()).setString('app_language', value);
  }

  /// 'classic' | 'modern' | 'cyber' | 'abstract': which UI design the app opens with.
  /// Values stored by older builds ('bold', and the retired classic UI) fall
  /// back to 'classic', which is the former "new look".
  String get design => switch (_prefs?.getString('design')) {
        'modern' => 'modern',
        'cyber' => 'cyber',
        'abstract' => 'abstract',
        _ => 'classic',
      };

  Future<void> setDesign(String value) async {
    await (await ready()).setString('design', value);
  }

  /// Open the full-screen player as soon as a station starts.
  bool get autoOpenPlayer => _prefs?.getBool('auto_open_player') ?? true;

  Future<void> setAutoOpenPlayer(bool value) async {
    await (await ready()).setBool('auto_open_player', value);
  }

  /// When true the stop control is an X instead of a square: it stops the
  /// stream and clears the player instead of parking it in the mini player.
  /// Off by default, so the existing stop button stays.
  bool get useStopX => _prefs?.getBool('stop_x') ?? false;

  Future<void> setUseStopX(bool value) async {
    await (await ready()).setBool('stop_x', value);
  }

  /// Stream address of the last station, so the next launch can offer it.
  String? get lastStation => _prefs?.getString('last_station');

  Future<void> setLastStation(String streamUrl) async {
    await (await ready()).setString('last_station', streamUrl);
  }

  Set<String> get favorites => _prefs?.getStringList('favorites')?.toSet() ?? {};

  bool isStationFavorite(String streamUrl) => favorites.contains(streamUrl);

  Future<void> toggleFavorite(String streamUrl) async {
    final favorites = this.favorites;
    if (!favorites.remove(streamUrl)) favorites.add(streamUrl);
    await (await ready()).setStringList('favorites', favorites.toList());
  }
}
