import 'dart:io';

import 'package:balkan_radio/data/station_repository.dart';
import 'package:balkan_radio/services/now_playing_service.dart';
import 'package:balkan_radio/services/title_sources.dart';
import 'package:flutter_test/flutter_test.dart';

/// Asks every title address for real. It is not part of `flutter test`,
/// because it fails whenever one of the stations' servers is down:
///
///     flutter test test/live/title_sources.dart
void main() {
  final service = NowPlayingService(
    sources: TitleSources.parse(File('now_playing.json').readAsStringSync()),
  );
  for (final station in StationRepository.allStations) {
    if (!service.supportsTitle(station.streamUrl)) continue;
    test(station.name, () async {
      // Null is fine: the station is between two songs.
      final title = await service.fetchTitleFor(station.streamUrl);
      // ignore: avoid_print
      print('${station.name}: $title');
    });
  }
}
