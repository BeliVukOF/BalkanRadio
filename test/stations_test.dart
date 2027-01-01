import 'dart:convert';
import 'dart:io';

import 'package:balkan_radio/data/region_preferences.dart';
import 'package:balkan_radio/data/station_manager.dart';
import 'package:balkan_radio/data/station_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the offline list matches stations/*.json', () {
    final published = [
      for (final region in StationManager.regions)
        ...jsonDecode(File('stations/$region.json').readAsStringSync()) as List,
    ];
    expect(
      StationRepository.allStations.map((s) => '${s.name} ${s.streamUrl}'),
      unorderedEquals(published.map((s) => '${s['name']} ${s['streamUrl']}')),
    );
  });

  test('a favorite Pink Rock becomes Rock Radio', () async {
    const rock = 'https://streaming.tdiradio.com/rockradio.mp3';
    SharedPreferences.setMockInitialValues({
      'favorites': ['https://x/a', 'https://edge9.pink.rs/rockstream', rock],
      'last_station': 'https://edge9.pink.rs/rockstream',
    });
    await RegionPreferences.init();
    final prefs = RegionPreferences();
    expect(prefs.favorites, {'https://x/a', rock});
    expect(prefs.lastStation, rock);
  });
}
