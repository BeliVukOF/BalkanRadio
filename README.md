# Balkan Radio

Android radio streaming app for the Balkans — **72 stations, 8 regions**, no ads, no accounts, no tracking.

Built with Flutter 3.47 / Dart 3.13, Material 3.

> **AI note:** this app was written in pair-programming with an AI assistant (Hermes Agent).
> Architecture, UI and every line of Dart/Kotlin in this repository were produced with AI help and
> then built, installed and verified on a real Android 16 device.

## Features

- **Streaming** — 72 public radio streams across Albania, Bosnia, Bulgaria, Croatia, Greece, Macedonia, Montenegro and Serbia
- **Background playback** — foreground media service with notification controls: previous, play or pause, next and stop (`audio_service` + `just_audio`)
- **Fades** — one second in on play, half a second out on pause, stop and station change
- **Reconnects** — three quiet attempts when a stream drops, then a message with the reason
- **Song names** — the current track is shown when the station publishes one ([42 stations today](#station-data-over-the-air-update)), either inside the audio stream or at the address the station's own website uses
- **Scrolling title** — a long song name scrolls like a news ticker in the mini player; in the media notification it goes into the title slot, which is the row Android scrolls
- **Favorites** — pinned to the top of every list, alphabetical inside each group
- **Search** — by station name or region, in any of the 9 languages, with or without accents ("grcka" finds Grčka)
- **Picks up where you left off** — the last station waits in the player after a restart
- **Sleep timer** — 5 to 90 minutes, with an option to close the app when it runs out
- **In-app update** — checks `version.json` on the repository and hands the downloaded APK to the system installer
- **Four designs** — Classic, Modern, Cyberpunk and Abstract, each with a light and a dark palette
- **Light / dark / system theme**, plus 9 UI languages that follow the system by default
- **Offline cache** — the station list is cached and bundled as a fallback, so the UI opens instantly and works without network
- **Android Auto** — the station tree is browsable from the car (regions → stations)
- **Landscape** — the station list and the full player reflow for a short viewport
- **Accessibility** — every control has a semantic label, contrast is unit-tested (≥ 4.5:1 in all eight palettes)

## Languages

English (source), Serbian, Bosnian, Croatian, Montenegrin, Macedonian, Albanian, Bulgarian, Greek.
Translations live in `lib/l10n/app_<code>.arb`; the app code stays English and every string is looked up
through `AppLocalizations`. Serbian resolves to `sr_Latn` so the Latin script matches the strings. A phone in any
other language gets English.

## Station data (over-the-air update)

The station catalogue lives in [`stations/`](stations) as one JSON file per region:

```json
[
  { "name": "Art FM", "streamUrl": "https://i2.streams.ovh:2200/ssl/artfm?mp=/stream", "region": "Greece" }
]
```

The app fetches these files from `raw.githubusercontent.com/BeliVukOF/BalkanRadio/main/stations/<region>.json`
on start (and from **Settings → Check for new stations**). To add, remove or replace a station:

1. edit the matching `stations/<region>.json`
2. commit and push to `main`
3. the app picks it up on the next launch — **no new APK needed**

Both `http://` and `https://` streams are supported (cleartext is enabled for the legacy shoutcast servers).

The 72 stations, and whether they publish the song that is playing (checked in January 2027):

| Region | Stations | With song names | Without |
|---|---|---|---|
| Serbia | 19 | Cool Radio, Naxi FM, Play, Radio S 1, Radio S 2, Radio S 3, Radio S 4, Radio S ExYu, Ritam Srca, Rock Radio | Hit FM, Karolina, Lola, Lollipop Radio, Nostalgie, Radio In, Radio Jat, Radio Morava, TDI |
| Greece | 16 | Cosmo FM, Easy FM, En Lefko, Kiss FM, Melodia FM, Plus Radio, Radio IN, RadioBoss, Rythmos, Trelown | Art FM, Church Of Greece FM, Focus FM, Minore FM, Notes FM, Thessaloniki FM |
| Macedonia | 11 | Just Music, Kanal 103, Life Radio, STIL Radio | Antenna 5, City Radio Skopje, MRT Radio 1, MRT Radio 2, MRT Radio 3, Radio Maria MK, Urban FM |
| Croatia | 10 | Banovina, Banovina Light, Banovina Turbo, Enter Zagreb, Extra Fm, Extra Fm Fresh, Extra Fm Throwback, Otvoreni Chill, Otvoreni Live | Laganini FM |
| Montenegro | 6 | Radio S1, Reggaeneracija | Antena M, Radio Berane, Radio Elmag, Radio Svetigora |
| Albania | 4 | My Music Radio, Top Albanian Radio | Radio Club FM, Radio Tirana 1 |
| Bosnia and Herzegovina | 4 | Dzungla 2, Dzungla 3, Kolubara | Dzungla 1 |
| Bulgaria | 2 | BG Energy, BG Veselina | - |
| **Total** | **72** | **42** | **30** |

`lib/data/station_repository.dart` holds the same 72 stations as the offline fallback. It mirrors
`stations/*.json`, so when you add a station there, add it here too.

## Song names (over-the-air update)

Most stations that publish the current song send it inside the audio stream, and the app reads it there. For the
others, [`now_playing.json`](now_playing.json) holds the address their own website uses. The app fetches that file
from `main` on start (version 1.3.23 and newer) and carries a copy for when GitHub cannot be reached.

```json
{ "station": "Life Radio", "match": "liferadio.ddns.net:8000/", "type": "json",
  "url": "https://radio.life.com.mk:10443/api/nowplaying/life_radio",
  "artist": "now_playing.song.artist", "title": "now_playing.song.title" }
```

- `match` is a part of the station's `streamUrl`.
- `type` says how to read the answer:
  - `json`: `artist` and `title` are paths into it
  - `html`: `artist` and `title` are regular expressions with one group
  - `icecast`: the server's status page, no paths needed
  - `stream`: the song is in the audio stream; `"titleFirst": true` swaps artist and title
  - `none`: show nothing, for a station whose title is wrong or stuck
- `notSongs` lists slogans and adverts to hide, as regular expressions.

When a title stops working, correct its entry, run `flutter test test/now_playing_test.dart` and
`flutter test test/live/title_sources.dart` (asks the real addresses), and push to `main`. Phones use it on the next
launch, **no new APK needed**. A new `type` does need an app update.

## Build

```sh
flutter pub get
flutter run                    # debug on a connected device
flutter build apk --release    # ~60 MB universal APK
```

Requirements: Flutter 3.47+, Android SDK 36, JDK 17. `minSdk` is 24 (Android 7), `targetSdk` 36 (Android 16),
with `arm64-v8a`, `armeabi-v7a` and `x86_64` native libraries.

**Release builds keep R8 disabled on purpose** (`android/app/build.gradle.kts`): minification strips the
Pigeon bridge that `shared_preferences` looks up at runtime, which silently kills every setting.

The release build is signed with the debug key — it is meant to be sideloaded, not published in a store.
Replace `signingConfig` before distributing it anywhere else.

## Project structure

```
lib/
  main.dart                 app shell: theme mode + locale driven by the provider
  l10n/                     .arb files + generated AppLocalizations, language matching
  models/radio_station.dart
  data/
    station_manager.dart    network fetch + offline cache
    station_repository.dart bundled fallback list
    station_search.dart     accent-free search, region names in every language
    region_preferences.dart all persisted user settings
  providers/radio_provider.dart   playback state, filters, sorting, prefs
  services/
    audio_handler.dart      AudioService + just_audio bridge, fades, reconnects
    now_playing_service.dart     song names, from the stream or the station's site
    title_sources.dart      reads now_playing.json, the list of those addresses
    car_browse.dart         Android Auto browse tree
    update_service.dart     checks version.json and downloads the new APK
  ui/
    bold/                   the four designs: home, player, theme, widgets
    screens/                settings, legal pages, update dialog
stations/                   one JSON file per region, the source of truth
now_playing.json            where each station publishes its song; the app reads it from `main`
privacy.html                public privacy policy
terms.html                  public terms of use
release.sh                  bump → analyze → test → build → publish
```

## Tests

```sh
flutter analyze
flutter test
```

The tests cover the fades and reconnects on a fake clock, the path from a tap to the player, Settings in
every language, the theme contrast, the search focus behaviour, the responsive layout,
the mini player, the notification metadata, the Android Auto tree and the update flow.

## Privacy

No account, no analytics, no ads, no third-party SDKs. Favorites, theme and language are stored on the device
only. Streams are fetched directly from the broadcasters, who can see your IP address like any other web request.
The full privacy policy and terms of service are inside the app (Settings → Legal), in all 9 languages, and as
[`privacy.html`](privacy.html) and [`terms.html`](terms.html) in this repository.

## Releases

APKs are published on the [releases page](https://github.com/BeliVukOF/BalkanRadio/releases).

`./release.sh` does the whole flow: it bumps the version, runs the analyzer and the tests, builds the release
APK, updates `version.json` with the new size and checksum, commits, pushes, creates the GitHub release and
verifies the uploaded file. `--dry-run` stops before the commit.

## License

MIT — see [`LICENSE`](LICENSE).
