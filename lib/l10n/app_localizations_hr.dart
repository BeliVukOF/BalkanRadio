// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get appName => 'Balkan Radio';

  @override
  String get navHeaderSubtitle => 'Radio stanice s Balkana';

  @override
  String get menuAllRegions => 'Regije';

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
  String get contentDescriptionPlay => 'Pokreni';

  @override
  String get contentDescriptionPause => 'Pauziraj';

  @override
  String get contentDescriptionStop => 'Zaustavi';

  @override
  String get contentDescriptionBack => 'Natrag';

  @override
  String get titleSettings => 'Postavke';

  @override
  String get titleEnabledRegions => 'Regije na popisu';

  @override
  String get titlePerformance => 'Player';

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
  String get labelRefreshStations => 'Osvježi popis stanica';

  @override
  String get descRefreshStations => 'Preuzima novododane stanice.';

  @override
  String msgStationsUpdated(int count) {
    return 'Popis je osvježen. Broj stanica: $count';
  }

  @override
  String get msgStationsUpdateFailed =>
      'Popis stanica nije se osvježio. Pokušaj ponovno.';

  @override
  String get titleAppearance => 'Izgled';

  @override
  String get labelTheme => 'Tema';

  @override
  String get themeSystem => 'Sustav';

  @override
  String get themeLight => 'Svijetla';

  @override
  String get themeDark => 'Tamna';

  @override
  String get languageSystem => 'Jezik sustava';

  @override
  String get searchHint => 'Pretraži stanice ili regije';

  @override
  String get noStationsFound => 'Nema rezultata. Provjeri naziv.';

  @override
  String get favoritesEmpty =>
      'Još nema omiljenih. Dodirni srce pokraj stanice da je dodaš.';

  @override
  String get msgKeepOneRegion => 'Ostavi uključenu barem jednu regiju.';

  @override
  String get msgPlayError => 'Stanica se nije pokrenula. Pokušaj ponovno.';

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
  String get privacyPolicy => 'Pravila privatnosti';

  @override
  String get termsOfService => 'Uvjeti korištenja';

  @override
  String get titleAbout => 'O aplikaciji';

  @override
  String aboutVersion(String version) {
    return 'Verzija $version';
  }

  @override
  String get privacyBody =>
      'Balkan Radio ne prikuplja, ne čuva i ne dijeli nikakve osobne podatke. Nema računa, nema praćenja, nema analitike i nema oglašavanja.\n\nOmiljene stanice, omogućene regije, tema i jezik čuvaju se samo na ovom uređaju.\n\nPopisi stanica i audio streamovi preuzimaju se izravno s poslužitelja trećih strana. Kao i kod svakog internetskog zahtjeva, ti poslužitelji mogu vidjeti vašu IP adresu.';

  @override
  String get termsBody =>
      'Aplikacija je besplatna i pruža se takva kakva jest, bez ikakvog jamstva.\n\nSve stanice su javni internetski streamovi u vlasništvu trećih strana. Aplikacija ih ne hosta, ne kontrolira i ne podržava, a njihova dostupnost i sadržaj mogu se promijeniti u svakom trenutku.\n\nPopisi stanica ažuriraju se iz repozitorija projekta na GitHubu. Ne koristite aplikaciju za nezakonite radnje.';

  @override
  String get msgStorageError => 'Nije spremljeno. Pokušaj ponovno.';

  @override
  String get msgPlaybackInterrupted => 'Veza je prekinuta. Pokušaj ponovno.';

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
  String get msgUpdateFailed => 'Provjera nije uspjela. Pokušaj ponovno.';

  @override
  String get msgUpdatePermissionNeeded =>
      'Dopusti da Balkan Radio instalira aplikacije, pa se vrati ovamo.';

  @override
  String get msgUpdateInstallFailed =>
      'Instalacija se nije otvorila. Pokušaj ponovno iz Postavki.';

  @override
  String get updateInstall => 'Instaliraj';

  @override
  String get labelAutoOpenPlayer => 'Automatski otvori player';

  @override
  String get descAutoOpenPlayer =>
      'Player se otvara preko cijelog zaslona čim stanica krene.';

  @override
  String get labelStopButtonX => 'X umjesto kvadrata za zaustavljanje';

  @override
  String get descStopButtonX =>
      'U aplikaciji, u obavijesti i na zaključanom zaslonu.';

  @override
  String get searchNotInFavorites =>
      'Nema rezultata među omiljenima. Odaberi „Sve stanice”.';

  @override
  String get searchNotInRegion =>
      'Nema rezultata za ovu regiju. Odaberi „Sve stanice”.';

  @override
  String get searchMaybeHidden =>
      'Nema rezultata. Provjeri naziv ili uključi regiju u Postavkama.';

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
      'Preuzimanje nije uspjelo. Pokušaj ponovno.';
}
