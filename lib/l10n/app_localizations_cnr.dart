// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Montenegrin (`cnr`).
class AppLocalizationsCnr extends AppLocalizations {
  AppLocalizationsCnr([String locale = 'cnr']) : super(locale);

  @override
  String get appName => 'Balkan Radio';

  @override
  String get navHeaderSubtitle => 'Radio stanice s Balkana';

  @override
  String get menuAllRegions => 'Regioni';

  @override
  String get menuFavorites => 'Omiljene';

  @override
  String get menuAlbania => 'Albanija';

  @override
  String get menuBosnia => 'Bosna i Hercegovina';

  @override
  String get menuBulgaria => 'Bugarska';

  @override
  String get menuCroatia => 'Hrvatska';

  @override
  String get menuGreece => 'Grčka';

  @override
  String get menuMacedonia => 'Makedonija';

  @override
  String get menuMontenegro => 'Crna Gora';

  @override
  String get menuSerbia => 'Srbija';

  @override
  String get nowPlayingDefault => 'Trenutno ništa ne svira';

  @override
  String get contentDescriptionPlay => 'Pusti';

  @override
  String get contentDescriptionPause => 'Pauziraj';

  @override
  String get contentDescriptionStop => 'Zaustavi';

  @override
  String get contentDescriptionBack => 'Nazad';

  @override
  String get titleSettings => 'Podešavanja';

  @override
  String get titleEnabledRegions => 'Regioni na listi';

  @override
  String get titlePerformance => 'Plejer';

  @override
  String get labelPowerSaving => 'Štednja baterije';

  @override
  String get descPowerSaving => 'Isključuje animacije.';

  @override
  String get titleLanguage => 'Jezik';

  @override
  String get labelSelectLanguage => 'Jezik aplikacije';

  @override
  String get titleContent => 'Stanice';

  @override
  String get labelRefreshStations => 'Osvježi listu stanica';

  @override
  String get descRefreshStations => 'Preuzima novododate stanice.';

  @override
  String msgStationsUpdated(int count) {
    return 'Lista je osvježena. Broj stanica: $count';
  }

  @override
  String get msgStationsUpdateFailed =>
      'Lista stanica se nije osvježila. Pokušaj ponovo.';

  @override
  String get titleAppearance => 'Izgled';

  @override
  String get labelTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Svijetla';

  @override
  String get themeDark => 'Tamna';

  @override
  String get languageSystem => 'Jezik sistema';

  @override
  String get searchHint => 'Pretraži stanice ili regione';

  @override
  String get noStationsFound => 'Nema rezultata. Provjeri naziv.';

  @override
  String get favoritesEmpty =>
      'Još nema omiljenih. Dodirni srce pored stanice da je dodaš.';

  @override
  String get msgKeepOneRegion => 'Ostavi uključen bar jedan region.';

  @override
  String get msgPlayError => 'Stanica se nije pokrenula. Pokušaj ponovo.';

  @override
  String get titleAllStations => 'Sve stanice';

  @override
  String get contentDescriptionClear => 'Obriši pretragu';

  @override
  String get contentDescriptionFavorite => 'Dodaj u omiljene';

  @override
  String get contentDescriptionUnfavorite => 'Ukloni iz omiljenih';

  @override
  String get titleLegal => 'Pravne informacije';

  @override
  String get privacyPolicy => 'Politika privatnosti';

  @override
  String get termsOfService => 'Uslovi korišćenja';

  @override
  String get titleAbout => 'O aplikaciji';

  @override
  String aboutVersion(String version) {
    return 'Verzija $version';
  }

  @override
  String get privacyBody =>
      'Balkan Radio ne prikuplja, ne čuva i ne dijeli nikakve lične podatke. Nema naloga, nema praćenja, nema analitike i nema oglašavanja.\n\nOmiljene stanice, omogućeni regioni, tema i jezik čuvaju se samo na ovom uređaju.\n\nListe stanica i audio strimovi preuzimaju se direktno sa servera trećih strana. Kao i kod svakog internet zahtjeva, ti serveri mogu vidjeti vašu IP adresu.';

  @override
  String get termsBody =>
      'Aplikacija je besplatna i pruža se takva kakva jeste, bez ikakve garancije.\n\nSve stanice su javni internet strimovi u vlasništvu trećih strana. Aplikacija ih ne hostuje, ne kontroliše i ne podržava, a njihova dostupnost i sadržaj se mogu promijeniti u svakom trenutku.\n\nListe stanica se ažuriraju iz repozitorijuma projekta na GitHub-u. Ne koristite aplikaciju za nezakonite radnje.';

  @override
  String get msgStorageError => 'Nije sačuvano. Pokušaj ponovo.';

  @override
  String get msgPlaybackInterrupted => 'Veza je prekinuta. Pokušaj ponovo.';

  @override
  String get titleDesign => 'Dizajn';

  @override
  String get designClassic => 'Klasik';

  @override
  String get designCyber => 'Cyberpunk';

  @override
  String get designModern => 'Modern';

  @override
  String get labelNowPlaying => 'Trenutno svira';

  @override
  String get labelSleepTimer => 'Tajmer za spavanje';

  @override
  String get sleepOff => 'Isključi';

  @override
  String get sleepCloseApp => 'Zatvori aplikaciju kad istekne vrijeme';

  @override
  String get contentDescriptionPreviousStation => 'Prethodna stanica';

  @override
  String get contentDescriptionNextStation => 'Sljedeća stanica';

  @override
  String get titleUpdate => 'Ažuriranje aplikacije';

  @override
  String get labelCheckForUpdate => 'Provjeri ima li nove verzije';

  @override
  String get updateAvailableTitle => 'Dostupna je nova verzija';

  @override
  String updateAvailableBody(String versionName) {
    return 'Nova verzija: $versionName';
  }

  @override
  String get updateNow => 'Preuzmi';

  @override
  String get updateLater => 'Kasnije';

  @override
  String get updateDownloading => 'Preuzimanje…';

  @override
  String get msgUpdateUpToDate => 'Imaš najnoviju verziju';

  @override
  String get msgUpdateFailed => 'Provjera nije uspjela. Pokušaj ponovo.';

  @override
  String get msgUpdatePermissionNeeded =>
      'Dozvoli da Balkan Radio instalira aplikacije, pa se vrati ovdje.';

  @override
  String get msgUpdateInstallFailed =>
      'Instalacija se nije otvorila. Pokušaj ponovo iz Podešavanja.';

  @override
  String get updateInstall => 'Instaliraj';

  @override
  String get labelAutoOpenPlayer => 'Automatski otvori plejer';

  @override
  String get descAutoOpenPlayer =>
      'Plejer se otvara preko cijelog ekrana čim stanica krene.';

  @override
  String get labelStopButtonX => 'X umjesto kvadrata za zaustavljanje';

  @override
  String get descStopButtonX =>
      'U aplikaciji, u obavještenju i na zaključanom ekranu.';

  @override
  String get searchNotInFavorites =>
      'Nema rezultata među omiljenim. Izaberi „Sve stanice“.';

  @override
  String get searchNotInRegion =>
      'Nema rezultata za ovaj region. Izaberi „Sve stanice“.';

  @override
  String get searchMaybeHidden =>
      'Nema rezultata. Provjeri naziv ili uključi region u Podešavanjima.';

  @override
  String get labelConnecting => 'Povezivanje…';

  @override
  String get labelLive => 'UŽIVO';

  @override
  String get designAbstract => 'Apstrakt';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get msgUpdateDownloadFailed =>
      'Preuzimanje nije uspjelo. Pokušaj ponovo.';
}
