// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Albanian (`sq`).
class AppLocalizationsSq extends AppLocalizations {
  AppLocalizationsSq([String locale = 'sq']) : super(locale);

  @override
  String get appName => 'Balkan Radio';

  @override
  String get navHeaderSubtitle => 'Stacione radio nga Ballkani';

  @override
  String get menuAllRegions => 'Rajonet';

  @override
  String get menuFavorites => 'Të preferuarat';

  @override
  String get menuAlbania => 'Shqipëria';

  @override
  String get menuBosnia => 'Bosnja dhe Hercegovina';

  @override
  String get menuBulgaria => 'Bullgaria';

  @override
  String get menuCroatia => 'Kroacia';

  @override
  String get menuGreece => 'Greqia';

  @override
  String get menuMacedonia => 'Maqedonia';

  @override
  String get menuMontenegro => 'Mali i Zi';

  @override
  String get menuSerbia => 'Serbia';

  @override
  String get nowPlayingDefault => 'Nuk po luhet asgjë';

  @override
  String get contentDescriptionPlay => 'Luaj';

  @override
  String get contentDescriptionPause => 'Pauzo';

  @override
  String get contentDescriptionStop => 'Ndalo';

  @override
  String get contentDescriptionBack => 'Mbrapa';

  @override
  String get titleSettings => 'Cilësimet';

  @override
  String get titleEnabledRegions => 'Rajonet në listë';

  @override
  String get titlePerformance => 'Luajtësi';

  @override
  String get labelPowerSaving => 'Kursimi i baterisë';

  @override
  String get descPowerSaving => 'Çaktivizon animacionet.';

  @override
  String get titleLanguage => 'Gjuha';

  @override
  String get labelSelectLanguage => 'Gjuha e aplikacionit';

  @override
  String get titleContent => 'Stacionet';

  @override
  String get labelRefreshStations => 'Rifresko listën e stacioneve';

  @override
  String get descRefreshStations => 'Merr stacionet e shtuara së fundi.';

  @override
  String msgStationsUpdated(int count) {
    return 'Lista u rifreskua. Stacione: $count';
  }

  @override
  String get msgStationsUpdateFailed =>
      'Lista e stacioneve nuk u rifreskua. Provo përsëri.';

  @override
  String get titleAppearance => 'Pamja';

  @override
  String get labelTheme => 'Tema';

  @override
  String get themeSystem => 'Sistemi';

  @override
  String get themeLight => 'E ndritshme';

  @override
  String get themeDark => 'E errët';

  @override
  String get languageSystem => 'Gjuha e sistemit';

  @override
  String get searchHint => 'Kërko stacione ose rajone';

  @override
  String get noStationsFound => 'Asnjë rezultat. Kontrollo emrin.';

  @override
  String get favoritesEmpty =>
      'Nuk ka ende të preferuara. Prek zemrën pranë një stacioni për ta shtuar.';

  @override
  String get msgKeepOneRegion => 'Lër të ndezur të paktën një rajon.';

  @override
  String get msgPlayError => 'Stacioni nuk u nis. Provo përsëri.';

  @override
  String get titleAllStations => 'Të gjitha stacionet';

  @override
  String get contentDescriptionClear => 'Pastro kërkimin';

  @override
  String get contentDescriptionFavorite => 'Shto te të preferuarat';

  @override
  String get contentDescriptionUnfavorite => 'Hiq nga të preferuarat';

  @override
  String get titleLegal => 'Informacion ligjor';

  @override
  String get privacyPolicy => 'Politika e privatësisë';

  @override
  String get termsOfService => 'Kushtet e shërbimit';

  @override
  String get titleAbout => 'Rreth aplikacionit';

  @override
  String aboutVersion(String version) {
    return 'Versioni $version';
  }

  @override
  String get privacyBody =>
      'Balkan Radio nuk mbledh, nuk ruan dhe nuk ndan asnjë të dhënë personale. Nuk ka llogari, nuk ka gjurmim, nuk ka analitikë dhe nuk ka reklama.\n\nStacionet e preferuara, rajonet e aktivizuara, tema dhe gjuha ruhen vetëm në këtë pajisje.\n\nListat e stacioneve dhe transmetimet audio shkarkohen direkt nga serverë të palëve të treta. Si çdo kërkesë në internet, ata serverë mund të shohin adresën tuaj IP.';

  @override
  String get termsBody =>
      'Aplikacioni është falas dhe ofrohet ashtu siç është, pa asnjë garanci.\n\nTë gjitha stacionet janë transmetime publike në internet në pronësi të palëve të treta. Aplikacioni nuk i strehon, nuk i kontrollon dhe nuk i mbështet ato, dhe disponueshmëria ose përmbajtja e tyre mund të ndryshojë në çdo kohë.\n\nListat e stacioneve përditësohen nga repozitoriumi i projektit në GitHub. Mos e përdorni aplikacionin për veprime të paligjshme.';

  @override
  String get msgStorageError => 'Nuk u ruajt. Provo përsëri.';

  @override
  String get msgPlaybackInterrupted => 'Lidhja u ndërpre. Provo përsëri.';

  @override
  String get titleDesign => 'Dizajni';

  @override
  String get designClassic => 'Klasik';

  @override
  String get designCyber => 'Cyberpunk';

  @override
  String get designModern => 'Modern';

  @override
  String get labelNowPlaying => 'Po luhet tani';

  @override
  String get labelSleepTimer => 'Kohëmatësi i gjumit';

  @override
  String get sleepOff => 'Çaktivizo';

  @override
  String get sleepCloseApp => 'Mbyll aplikacionin kur mbaron koha';

  @override
  String get contentDescriptionPreviousStation => 'Stacioni i mëparshëm';

  @override
  String get contentDescriptionNextStation => 'Stacioni tjetër';

  @override
  String get titleUpdate => 'Përditësimi i aplikacionit';

  @override
  String get labelCheckForUpdate => 'Kontrollo për një version të ri';

  @override
  String get updateAvailableTitle => 'Ka një version të ri';

  @override
  String updateAvailableBody(String versionName) {
    return 'Versioni i ri: $versionName';
  }

  @override
  String get updateNow => 'Shkarko';

  @override
  String get updateLater => 'Më vonë';

  @override
  String get updateDownloading => 'Duke u shkarkuar…';

  @override
  String get msgUpdateUpToDate => 'Ke versionin më të fundit';

  @override
  String get msgUpdateFailed => 'Kontrolli nuk u krye. Provo përsëri.';

  @override
  String get msgUpdatePermissionNeeded =>
      'Lejoje Balkan Radio të instalojë aplikacione, pastaj kthehu këtu.';

  @override
  String get msgUpdateInstallFailed =>
      'Instalimi nuk u hap. Provo përsëri nga Cilësimet.';

  @override
  String get updateInstall => 'Instalo';

  @override
  String get labelAutoOpenPlayer => 'Hap luajtësin automatikisht';

  @override
  String get descAutoOpenPlayer =>
      'Luajtësi hapet në ekran të plotë sapo nis stacioni.';

  @override
  String get labelStopButtonX => 'X në vend të katrorit për ndalim';

  @override
  String get descStopButtonX =>
      'Në aplikacion, në njoftim dhe në ekranin e kyçur.';

  @override
  String get searchNotInFavorites =>
      'Asnjë rezultat te të preferuarat. Zgjidh “Të gjitha stacionet”.';

  @override
  String get searchNotInRegion =>
      'Asnjë rezultat për këtë rajon. Zgjidh “Të gjitha stacionet”.';

  @override
  String get searchMaybeHidden =>
      'Asnjë rezultat. Kontrollo emrin ose ndize rajonin te Cilësimet.';

  @override
  String get labelConnecting => 'Duke u lidhur…';

  @override
  String get labelLive => 'LIVE';

  @override
  String get designAbstract => 'Abstrakt';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get msgUpdateDownloadFailed =>
      'Shkarkimi nuk përfundoi. Provo përsëri.';
}
