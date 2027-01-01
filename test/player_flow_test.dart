import 'dart:async';

import 'package:audio_service/audio_service.dart' show MediaAction;
import 'package:balkan_radio/l10n/app_locale.dart';
import 'package:balkan_radio/main.dart';
import 'package:balkan_radio/models/radio_station.dart';
import 'package:balkan_radio/providers/radio_provider.dart';
import 'package:balkan_radio/services/audio_handler.dart';
import 'package:balkan_radio/services/update_service.dart';
import 'package:balkan_radio/ui/bold/bold_now_playing.dart';
import 'package:balkan_radio/ui/bold/bold_widgets.dart';
import 'package:balkan_radio/ui/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_player.dart';

/// The whole app, from a tap to the fake player and back.
void main() {
  late FakePlayer player;
  late RadioProvider provider;
  late RadioAudioHandler audio;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.audio_session'),
      (call) async => null,
    );
  });

  Future<void> pumpApp(WidgetTester tester, {String language = 'en'}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    player = FakePlayer();
    audio = RadioAudioHandler(player: player);
    provider = RadioProvider(audio: audio);
    await provider.setAppLanguage(language);
    await provider.setAutoOpenPlayer(true);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<RadioProvider>.value(value: provider),
          ChangeNotifierProvider(create: (_) => UpdateService()),
        ],
        child: const BalkanRadioApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(provider.allStations, isNotEmpty);
  }

  /// Ends every timer, so the test framework does not complain about them.
  Future<void> close(WidgetTester tester) async {
    unawaited(provider.stop());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
    provider.dispose();
    await tester.pump(const Duration(seconds: 40));
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  RadioStation rowStation(WidgetTester tester, int index) => tester
      .widgetList<BoldStationRow>(find.byType(BoldStationRow))
      .elementAt(index)
      .station;

  testWidgets('connecting is shown until the station is heard', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(BoldStationRow).first);
    await tester.pump(const Duration(milliseconds: 50));

    expect(provider.isConnecting, isTrue);
    expect(find.text('Connecting…'), findsOneWidget);

    await settle(tester);
    expect(find.byType(BoldNowPlaying), findsOneWidget,
        reason: 'the player opens once the station plays');
    expect(find.text('Connecting…'), findsNothing);
    expect(find.text('LIVE'), findsOneWidget);

    unawaited(provider.togglePlayPause());
    await settle(tester);
    expect(find.text('LIVE'), findsNothing, reason: 'paused is not live');
    await close(tester);
  });

  testWidgets('a station that does not start stays, with the reason',
      (tester) async {
    await pumpApp(tester);
    player.failLoads = true;
    final station = rowStation(tester, 0);
    await tester.tap(find.byType(BoldStationRow).first);
    await settle(tester);

    expect(find.byType(BoldNowPlaying), findsNothing);
    expect(provider.currentStation, station);
    expect(find.text('The station did not start. Try again.'), findsOneWidget);

    // Play tries the same station again.
    player.failLoads = false;
    unawaited(provider.togglePlayPause());
    await settle(tester);
    expect(provider.playbackProblem, isNull);
    expect(player.playing, isTrue);
    await close(tester);
  });

  testWidgets('a dropped station reports it in the open player',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(BoldStationRow).first);
    await settle(tester);

    player.failLoads = true;
    player.emit(ProcessingState.completed);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Connecting…'), findsOneWidget,
        reason: 'it tries again before it gives up');
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('The connection dropped. Try again.'), findsOneWidget);
    await close(tester);
  });

  testWidgets('next keeps to the searched list after the search is cleared',
      (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'otvoreni');
    await tester.pump();
    final first = rowStation(tester, 0);
    final second = rowStation(tester, 1);
    await tester.tap(find.byType(BoldStationRow).first);
    await settle(tester);
    expect(provider.currentStation, first);

    provider.setSearchQuery('');
    await tester.tap(find.byIcon(Icons.skip_next_rounded));
    await settle(tester);
    expect(provider.currentStation, second);
    await close(tester);
  });

  testWidgets('a song name inside the stream is shown until it ends',
      (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'cool radio');
    await tester.pump();
    await tester.tap(find.byType(BoldStationRow).first);
    await settle(tester);
    player.sendTitle('Jala Brat &amp; Buba Corelli - Coco');
    await settle(tester);
    const song = 'Jala Brat & Buba Corelli - Coco';
    expect(provider.nowPlayingTitle, song);
    expect(audio.mediaItem.value!.title, song);

    unawaited(audio.skipToNext());
    await tester.pump(const Duration(milliseconds: 700));
    expect(provider.nowPlayingTitle, isNull);
    await close(tester);
  });

  testWidgets('a quick pause and play keeps the song name', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'cool radio');
    await tester.pump();
    await tester.tap(find.byType(BoldStationRow).first);
    await settle(tester);
    player.sendTitle('A - B');
    await settle(tester);
    unawaited(provider.togglePlayPause());
    await tester.pump(const Duration(milliseconds: 100));
    unawaited(provider.togglePlayPause());
    await settle(tester);
    expect(provider.nowPlayingTitle, 'A - B');
    await close(tester);
  });

  testWidgets('the notification changes stations', (tester) async {
    await pumpApp(tester, language: 'hr');
    final first = rowStation(tester, 0);
    final second = rowStation(tester, 1);
    final third = rowStation(tester, 2);
    await tester.tap(find.byType(BoldStationRow).first);
    await settle(tester);

    final state = audio.playbackState.value;
    expect(state.controls.map((c) => c.action), [
      MediaAction.skipToPrevious,
      MediaAction.pause,
      MediaAction.skipToNext,
      MediaAction.stop,
    ]);
    expect(state.controls[2].label, 'Sljedeća stanica');
    expect(state.androidCompactActionIndices, [0, 1, 2]);

    // Two quick presses move two stations.
    unawaited(audio.skipToNext());
    await tester.pump(const Duration(milliseconds: 50));
    unawaited(audio.skipToNext());
    await settle(tester);
    await settle(tester);
    expect(provider.currentStation, third);
    expect(audio.mediaItem.value!.id, third.streamUrl);
    expect(player.playing, isTrue);

    unawaited(audio.skipToPrevious());
    await settle(tester);
    expect(provider.currentStation, second);

    // From a pause it starts the other station.
    unawaited(audio.pause());
    await settle(tester);
    unawaited(audio.skipToPrevious());
    await settle(tester);
    expect(provider.currentStation, first);
    expect(player.playing, isTrue);

    unawaited(audio.stop());
    await tester.pump(const Duration(milliseconds: 100));
    unawaited(audio.skipToNext());
    await settle(tester);
    expect(provider.currentStation, isNull);
    expect(player.playing, isFalse);
    await close(tester);
  });

  testWidgets('search needs no accents and knows every language',
      (tester) async {
    await pumpApp(tester);
    for (final query in ['grcka', 'Greece', 'ελλαδα', 'GRČKA']) {
      provider.setSearchQuery(query);
      final regions =
          provider.getFilteredStations().map((s) => s.region).toSet();
      expect(regions, {'Greece'}, reason: query);
    }
    await close(tester);
  });

  testWidgets('back clears the search and the region before leaving',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Regions'));
    await tester.pump();
    await tester.tap(find.text('Greece'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.textContaining('No match in this region'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(provider.searchQuery, isEmpty);
    expect(rowStation(tester, 0).region, 'Greece');

    await tester.binding.handlePopRoute();
    await tester.pump();
    final regions = tester
        .widgetList<BoldStationRow>(find.byType(BoldStationRow))
        .map((row) => row.station.region)
        .toSet();
    expect(regions.length, greaterThan(1));
    await close(tester);
  });

  testWidgets('the last station waits in the player after a restart',
      (tester) async {
    await pumpApp(tester);
    final station = provider.allStations.last;
    unawaited(provider.playStation(station));
    await settle(tester);
    await close(tester);

    await pumpApp(tester);
    await settle(tester);
    expect(provider.currentStation, station);
    expect(provider.isPlaying, isFalse);
    expect(player.loads, isEmpty);

    unawaited(provider.togglePlayPause());
    await settle(tester);
    expect(player.playing, isTrue);
    await close(tester);
  });

  for (final language in languageNames.keys) {
    testWidgets('Settings and its dialogs open in $language', (tester) async {
      await pumpApp(tester, language: language);
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await settle(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.translate));
      await settle(tester);
      expect(find.text('Ελληνικά'), findsWidgets);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  test('the phone language is matched, and English is the fallback', () {
    Locale pick(List<Locale> wanted) =>
        resolveSystemLocale(wanted, appSupportedLocales);
    expect(pick(const [Locale('de', 'DE')]), const Locale('en'));
    expect(pick(const [Locale('de', 'DE'), Locale('hr', 'HR')]),
        const Locale('hr'));
    expect(pick(const [Locale('sr', 'RS')]), serbianLatin);
    expect(pick(const [Locale('sr', 'ME')]), const Locale('cnr'));
    expect(pick(const [Locale('en', 'ME')]), const Locale('en'));
    expect(pick(const []), const Locale('en'));
  });
}
