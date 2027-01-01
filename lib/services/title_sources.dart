import 'dart:convert';

import 'package:http/http.dart' as http;

import 'stream_title.dart';

/// How to learn the song of each station, read from `now_playing.json`.
///
/// The app reads that file from the repository on every start, so an address
/// that changed is fixed there without a new release. Stations it does not
/// list send the song inside their stream, or nowhere.
class TitleSources {
  TitleSources._(this._sources, this._notSongs);

  static final empty = TitleSources._(const [], null);

  /// Throws on a file this version cannot read, so the caller keeps the last
  /// good one. A single bad entry is skipped.
  factory TitleSources.parse(String text) {
    final data = jsonDecode(text) as Map<String, dynamic>;
    if (data['version'] != 1) throw const FormatException('unknown version');
    final sources = <TitleSource>[];
    for (final entry in data['stations'] as List) {
      try {
        sources.add(TitleSource._(entry as Map<String, dynamic>));
      } catch (_) {}
    }
    final patterns = (data['notSongs'] as List).cast<String>();
    return TitleSources._(
      sources,
      patterns.isEmpty
          ? null
          : RegExp('^(${patterns.join('|')})\$', caseSensitive: false),
    );
  }

  final List<TitleSource> _sources;
  final RegExp? _notSongs;

  TitleSource? of(String streamUrl) {
    for (final source in _sources) {
      if (streamUrl.contains(source.match)) return source;
    }
    return null;
  }

  /// "Artist - Title", or null when [raw] is no song.
  String? clean(String? raw, {bool titleFirst = false}) {
    if (raw == null) return null;
    final title = cleanTitle(raw, titleFirst: titleFirst);
    return title == null || (_notSongs?.hasMatch(title) ?? false)
        ? null
        : title;
  }
}

enum _Type { stream, none, json, html, icecast }

/// One entry of `now_playing.json`.
///
/// * `stream`: inside the audio stream, `titleFirst` when it is backwards
/// * `none`: what the station sends is wrong, show nothing
/// * `icecast`: the server's status page, which lists every mount
/// * `json`: `artist` and `title` are paths such as `song.artist`
/// * `html`: `artist` and `title` are patterns with one group
class TitleSource {
  TitleSource._(Map<String, dynamic> data)
      : match = data['match'] as String,
        titleFirst = data['titleFirst'] == true,
        _type = _Type.values.byName(data['type'] as String),
        _artist = data['artist'] as String? ?? '',
        _title = data['title'] as String? ?? '',
        _url = Uri.parse(data['url'] as String? ?? '') {
    if (match.isEmpty) throw const FormatException('empty match');
    if (isPolled && !_url.isScheme('http') && !_url.isScheme('https')) {
      throw const FormatException('no address');
    }
    if (_type == _Type.html) {
      RegExp(_artist);
      RegExp(_title);
    }
  }

  static const Duration _timeout = Duration(seconds: 8);

  /// Part of the stream address this entry is for.
  final String match;
  final bool titleFirst;
  final _Type _type;
  final String _artist;
  final String _title;
  final Uri _url;

  bool get isInStream => _type == _Type.stream;

  /// Has an address of its own to ask.
  bool get isPolled => !isInStream && _type != _Type.none;

  /// Null between songs; throws when there is no usable answer.
  Future<String?> fetch(http.Client client, String streamUrl) async {
    final res = await client.get(_url).timeout(_timeout);
    if (res.statusCode != 200) {
      throw http.ClientException('status ${res.statusCode}', _url);
    }
    final body = utf8.decode(res.bodyBytes, allowMalformed: true);
    switch (_type) {
      case _Type.icecast:
        return _icecast(jsonDecode(body), streamUrl);
      case _Type.html:
        String? find(String pattern) =>
            RegExp(pattern).firstMatch(body)?.group(1);
        return _join(find(_artist), find(_title));
      default:
        final data = jsonDecode(_withoutCallback(body));
        return _join(_at(data, _artist), _at(data, _title));
    }
  }

  static String? _join(Object? artist, Object? title) {
    final parts = [artist, title]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty);
    return parts.isEmpty ? null : parts.join(' - ');
  }

  /// Some answers are a script: `NowOnAir({...})`.
  static String _withoutCallback(String body) {
    final text = body.trim();
    if (text.startsWith('{') || text.startsWith('[')) return text;
    return text.substring(text.indexOf('(') + 1, text.lastIndexOf(')'));
  }

  /// Follows `a.b.0.c`, also into JSON that is packed in a string.
  static Object? _at(Object? data, String path) {
    var value = data;
    for (final key in path.split('.')) {
      if (value is String) value = jsonDecode(value);
      value = switch (value) {
        Map() => value[key],
        List() => value.elementAtOrNull(int.parse(key)),
        _ => null,
      };
    }
    return value;
  }

  static String? _icecast(dynamic status, String streamUrl) {
    final raw = status['icestats']?['source'];
    // Icecast writes a bare object instead of a list for a single mount.
    final sources = raw is List ? raw : [raw];
    final mount = '/${Uri.parse(streamUrl).pathSegments.last}'.toLowerCase();
    for (final source in sources) {
      if (source is! Map) continue;
      final listenUrl = (source['listenurl'] as String? ?? '').toLowerCase();
      if (listenUrl.endsWith(mount)) return source['title'] as String?;
    }
    return null;
  }
}
