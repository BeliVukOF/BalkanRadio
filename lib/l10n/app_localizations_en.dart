// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Balkan Radio';

  @override
  String get navHeaderSubtitle => 'Radio from the Balkans';

  @override
  String get menuAllRegions => 'Regions';

  @override
  String get menuFavorites => 'Favorites';

  @override
  String get menuAlbania => 'Albania';

  @override
  String get menuBosnia => 'Bosnia and Herzegovina';

  @override
  String get menuBulgaria => 'Bulgaria';

  @override
  String get menuCroatia => 'Croatia';

  @override
  String get menuGreece => 'Greece';

  @override
  String get menuMacedonia => 'Macedonia';

  @override
  String get menuMontenegro => 'Montenegro';

  @override
  String get menuSerbia => 'Serbia';

  @override
  String get nowPlayingDefault => 'Nothing is playing';

  @override
  String get contentDescriptionPlay => 'Play';

  @override
  String get contentDescriptionPause => 'Pause';

  @override
  String get contentDescriptionStop => 'Stop';

  @override
  String get contentDescriptionBack => 'Back';

  @override
  String get titleSettings => 'Settings';

  @override
  String get titleEnabledRegions => 'Regions in the list';

  @override
  String get titlePerformance => 'Player';

  @override
  String get labelPowerSaving => 'Battery saver';

  @override
  String get descPowerSaving => 'Turns off animations.';

  @override
  String get titleLanguage => 'Language';

  @override
  String get labelSelectLanguage => 'App language';

  @override
  String get titleContent => 'Stations';

  @override
  String get labelRefreshStations => 'Refresh the station list';

  @override
  String get descRefreshStations => 'Picks up newly added stations.';

  @override
  String msgStationsUpdated(int count) {
    return 'Station list refreshed. Stations: $count';
  }

  @override
  String get msgStationsUpdateFailed =>
      'The station list did not refresh. Try again.';

  @override
  String get titleAppearance => 'Appearance';

  @override
  String get labelTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSystem => 'System language';

  @override
  String get searchHint => 'Search stations or regions';

  @override
  String get noStationsFound => 'No match. Check the name.';

  @override
  String get favoritesEmpty =>
      'No favorites yet. Tap the heart next to a station to add it.';

  @override
  String get msgKeepOneRegion => 'Keep at least one region on.';

  @override
  String get msgPlayError => 'The station did not start. Try again.';

  @override
  String get titleAllStations => 'All stations';

  @override
  String get contentDescriptionClear => 'Clear search';

  @override
  String get contentDescriptionFavorite => 'Add to favorites';

  @override
  String get contentDescriptionUnfavorite => 'Remove from favorites';

  @override
  String get titleLegal => 'Legal';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get titleAbout => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get privacyBody =>
      'Balkan Radio does not collect, store or share any personal data. There is no account, no tracking, no analytics and no advertising.\n\nYour favorites, enabled regions, theme and language are saved only on this device.\n\nStation lists and audio streams are downloaded directly from third-party servers. As with any internet request, those servers can see your IP address.';

  @override
  String get termsBody =>
      'The app is free of charge and provided as is, without any warranty.\n\nAll stations are public internet streams owned by third parties. The app does not host, control or endorse them, and their availability or content may change at any time.\n\nStation lists are updated from the project repository on GitHub. Do not use the app for anything unlawful.';

  @override
  String get msgStorageError => 'That was not saved. Try again.';

  @override
  String get msgPlaybackInterrupted => 'The connection dropped. Try again.';

  @override
  String get titleDesign => 'Design';

  @override
  String get designClassic => 'Classic';

  @override
  String get designCyber => 'Cyberpunk';

  @override
  String get designModern => 'Modern';

  @override
  String get labelNowPlaying => 'Now playing';

  @override
  String get labelSleepTimer => 'Sleep timer';

  @override
  String get sleepOff => 'Turn off';

  @override
  String get sleepCloseApp => 'Close the app when time is up';

  @override
  String get contentDescriptionPreviousStation => 'Previous station';

  @override
  String get contentDescriptionNextStation => 'Next station';

  @override
  String get titleUpdate => 'App update';

  @override
  String get labelCheckForUpdate => 'Check for a new version';

  @override
  String get updateAvailableTitle => 'A new version is available';

  @override
  String updateAvailableBody(String versionName) {
    return 'New version: $versionName';
  }

  @override
  String get updateNow => 'Download';

  @override
  String get updateLater => 'Later';

  @override
  String get updateDownloading => 'Downloading…';

  @override
  String get msgUpdateUpToDate => 'You have the latest version';

  @override
  String get msgUpdateFailed => 'Could not check for a new version. Try again.';

  @override
  String get msgUpdatePermissionNeeded =>
      'Allow Balkan Radio to install apps, then come back here.';

  @override
  String get msgUpdateInstallFailed =>
      'The installer did not open. Try again from Settings.';

  @override
  String get updateInstall => 'Install';

  @override
  String get labelAutoOpenPlayer => 'Open the player automatically';

  @override
  String get descAutoOpenPlayer =>
      'The full-screen player opens as soon as a station starts.';

  @override
  String get labelStopButtonX => 'X instead of the stop square';

  @override
  String get descStopButtonX =>
      'In the app, the notification and on the lock screen.';

  @override
  String get searchNotInFavorites =>
      'No match in your favorites. Choose “All stations”.';

  @override
  String get searchNotInRegion =>
      'No match in this region. Choose “All stations”.';

  @override
  String get searchMaybeHidden =>
      'No match. Check the name or turn the region on in Settings.';

  @override
  String get labelConnecting => 'Connecting…';

  @override
  String get labelLive => 'LIVE';

  @override
  String get designAbstract => 'Abstract';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get msgUpdateDownloadFailed =>
      'The download did not finish. Try again.';
}
