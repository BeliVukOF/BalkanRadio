import 'dart:convert';
import 'dart:io';

import 'package:balkan_radio/data/station_repository.dart';
import 'package:balkan_radio/services/now_playing_service.dart';
import 'package:balkan_radio/services/title_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reads the stations' answers from samples of the real ones. The live check
/// of the addresses is test/live/title_sources.dart.
void main() {
  final sources = TitleSources.parse(File('now_playing.json').readAsStringSync());

  Future<String?> fetch(String streamUrl, String address, String answer) {
    final service = NowPlayingService(
      sources: sources,
      client: MockClient((request) async => request.url.toString() == address
          ? http.Response.bytes(_utf8(answer), 200)
          : http.Response('', 404)),
    );
    return service.fetchTitleFor(streamUrl);
  }

  test('Icecast: the song of the right mount', () async {
    const status = '{"icestats":{"source":['
        '{"listenurl":"http://h:80/mmr","title":"Tiri X Besa - Nihna"},'
        '{"listenurl":"http://h:80/tar","title":"Top 100 | TOP RADIO"}]}}';
    const address = 'https://live.top-media.al/status-json.xsl';
    expect(await fetch('https://live.top-media.al/mmr', address, status),
        'Tiri X Besa - Nihna');
    expect(await fetch('https://live.top-media.al/tar', address, status),
        isNull);
    expect(
      await fetch(
        'http://168.119.74.185:8150/live',
        'http://168.119.74.185:8150/status-json.xsl',
        '{"icestats":{"source":{"listenurl":"http://h/live","title":"One"}}}',
      ),
      'One',
    );
  });

  test('Otvoreni, Melodia and Radio S', () async {
    expect(
      await fetch(
        'https://stream.otvoreni.hr/chill',
        'https://otvoreni.hr/umbraco/Surface/NowPlayingSurface/GetNowPlaying'
            '?stream=chill',
        '{"artist":"Gibonni","title":"Libar"}',
      ),
      'Gibonni - Libar',
    );
    expect(
      await fetch(
        'https://stream.rcs.revma.com/8tdwa6ez1duvv',
        'https://radiomelodia.gr/api/nowonair/',
        'NowOnAir({"artist":"ABBA","title":"Waterloo (live)"});',
      ),
      'ABBA - Waterloo (live)',
    );
    expect(
      await fetch(
        'https://stream.radios.rs:9042/;*.mp3',
        'https://www.radios.rs/includes/get/now-playing-json.php?radio=s_ex_yu',
        '{"radio_id":"11","artist":"Justin Bieber","song":"Sorry"}',
      ),
      'Justin Bieber - Sorry',
    );
  });

  test('Naxi, Kiss FM, Life Radio and BG Veselina', () async {
    expect(
      await fetch(
        'https://naxi128.streaming.rs:9152/;*.mp3',
        'https://firestore.googleapis.com/v1/projects/naxiproject/databases/'
            '(default)/documents/now_playing/naxi',
        r'{"fields":{"now_playing_json":{"stringValue":'
            r'"{\"now_playing\":{\"title\":\"Uzalud Pitas\",\"artist\":\"Haustor\"}}"}}}',
      ),
      'Haustor - Uzalud Pitas',
    );
    expect(
      await fetch(
        'https://kissfm.live24.gr/kissfmathens',
        'https://www.kiss929.gr/on-air/last-played',
        '<p class="a" data-type="np-artist">JENNIFER LOPEZ</p>'
            '<p data-type="np-title" class="b">WAITING FOR TONIGHT</p>',
      ),
      'JENNIFER LOPEZ - WAITING FOR TONIGHT',
    );
    expect(
      await fetch(
        'http://liferadio.ddns.net:8000/;',
        'https://radio.life.com.mk:10443/api/nowplaying/life_radio',
        '{"now_playing":{"song":{"artist":"Bryan Ferry",'
            '"title":"More than this"}}}',
      ),
      'Bryan Ferry - More than this',
    );
    expect(
      await fetch(
        'https://bss1.neterra.tv/veselina/veselina.m3u8',
        'https://www.radioveselina.bg/vitosha/song.php',
        '{"performer":"Славка Калчева","name":"Бяла Роза"}',
      ),
      'Славка Калчева - Бяла Роза',
    );
  });

  test('titles inside the stream', () {
    final service = NowPlayingService(sources: sources);
    const play = 'http://stream.playradio.rs:8001/play.mp3';
    service.setStreamTitle(play, 'PINK - SO WHAT');
    expect(service.titleFor(play), 'PINK - SO WHAT');
    service.setStreamTitle(
        play, 'Instaliraj Play radio aplikaciju za Android Google smart TV');
    expect(service.titleFor(play), isNull);

    const stuck = 'http://cast5.asurahosting.com/proxy/soundset/stream';
    service.setStreamTitle(stuck, 'CRANBERRIES - I Can\'t Be With You');
    expect(service.titleFor(stuck), isNull);
  });

  test('texts that are no song are hidden', () {
    for (final raw in [
      'Antenna5 Radio Network ',
      'RADIO MARIA MACEDONIA - Strumica',
      'Jagodina 91,9 FM - Radio Morava',
      'MUSIC SPOT 2',
      'Stil Radio - EDNOSTAVNO PORAZLICNI',
      'Top 100 Songs Of 2026 | TOP RADIO',
      'Life Radio - Not Available Right Now',
    ]) {
      expect(sources.clean(raw), isNull, reason: raw);
    }
    expect(
      sources.clean('NE ZOVI MOJ BROJ - PIRATI',
          titleFirst: sources
              .of('https://audio.radio-banovina.hr:7008/stream')!
              .titleFirst),
      'PIRATI - NE ZOVI MOJ BROJ',
    );
  });

  test('every entry is read and belongs to a station', () {
    final stations = StationRepository.allStations.map((s) => s.streamUrl);
    final data = jsonDecode(File('now_playing.json').readAsStringSync());
    for (final entry in data['stations'] as List) {
      final match = entry['match'] as String;
      final urls = stations.where((url) => url.contains(match));
      expect(urls, isNotEmpty, reason: match);
      expect(sources.of(urls.first)?.match, match);
    }
  });

  test('a file it cannot read is refused, a bad entry is skipped', () {
    expect(() => TitleSources.parse('<html>'), throwsFormatException);
    expect(
      () => TitleSources.parse('{"version":2,"stations":[],"notSongs":[]}'),
      throwsFormatException,
    );
    final list = TitleSources.parse('{"version":1,"notSongs":[],"stations":['
        '{"match":"a","type":"new"},{"match":"b","type":"none"},'
        '{"match":"","type":"none"},{"match":"c","type":"json"}]}');
    expect(list.of('a'), isNull);
    expect(list.of('b'), isNotNull);
    expect(list.of('c'), isNull);
  });

  testWidgets('the list on GitHub replaces the one in the app',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    http.Response answer(String body) => http.Response(body, 200);
    final service = NowPlayingService(
      client: MockClient((request) async => request.url.path.endsWith('.json')
          ? answer('{"version":1,"notSongs":[],"stations":[{"match":"x/new",'
              '"type":"json","url":"https://x/song","title":"t"}]}')
          : answer('{"t":"Song"}')),
    );
    service.watch('https://x/new');
    await service.loadSources();
    await tester.pump();
    expect(service.titleFor('https://x/new'), 'Song',
        reason: 'the station that is playing uses it at once');

    // Without a network the stored list still counts.
    final offline = NowPlayingService(
      client: MockClient((_) async => http.Response('', 500)),
    );
    await offline.loadSources();
    expect(offline.supportsTitle('https://x/new'), isTrue);
    service.dispose();
    offline.dispose();
  });
}

List<int> _utf8(String text) => utf8.encode(text);
