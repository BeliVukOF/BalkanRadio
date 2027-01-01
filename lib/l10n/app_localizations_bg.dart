// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get appName => 'Balkan Radio';

  @override
  String get navHeaderSubtitle => 'Радиостанции от Балканите';

  @override
  String get menuAllRegions => 'Региони';

  @override
  String get menuFavorites => 'Любими';

  @override
  String get menuAlbania => 'Албания';

  @override
  String get menuBosnia => 'Босна и Херцеговина';

  @override
  String get menuBulgaria => 'България';

  @override
  String get menuCroatia => 'Хърватия';

  @override
  String get menuGreece => 'Гърция';

  @override
  String get menuMacedonia => 'Македония';

  @override
  String get menuMontenegro => 'Черна гора';

  @override
  String get menuSerbia => 'Сърбия';

  @override
  String get nowPlayingDefault => 'В момента нищо не свири';

  @override
  String get contentDescriptionPlay => 'Пусни';

  @override
  String get contentDescriptionPause => 'Пауза';

  @override
  String get contentDescriptionStop => 'Спри';

  @override
  String get contentDescriptionBack => 'Назад';

  @override
  String get titleSettings => 'Настройки';

  @override
  String get titleEnabledRegions => 'Региони в списъка';

  @override
  String get titlePerformance => 'Плейър';

  @override
  String get labelPowerSaving => 'Пестене на батерията';

  @override
  String get descPowerSaving => 'Изключва анимациите.';

  @override
  String get titleLanguage => 'Език';

  @override
  String get labelSelectLanguage => 'Език на приложението';

  @override
  String get titleContent => 'Станции';

  @override
  String get labelRefreshStations => 'Обнови списъка със станции';

  @override
  String get descRefreshStations => 'Изтегля новодобавените станции.';

  @override
  String msgStationsUpdated(int count) {
    return 'Списъкът е обновен. Брой станции: $count';
  }

  @override
  String get msgStationsUpdateFailed =>
      'Списъкът със станции не се обнови. Опитай отново.';

  @override
  String get titleAppearance => 'Изглед';

  @override
  String get labelTheme => 'Тема';

  @override
  String get themeSystem => 'Система';

  @override
  String get themeLight => 'Светла';

  @override
  String get themeDark => 'Тъмна';

  @override
  String get languageSystem => 'Език на системата';

  @override
  String get searchHint => 'Търсене на станции или региони';

  @override
  String get noStationsFound => 'Няма резултати. Провери името.';

  @override
  String get favoritesEmpty =>
      'Все още няма любими. Докосни сърцето до станция, за да я добавиш.';

  @override
  String get msgKeepOneRegion => 'Остави включен поне един регион.';

  @override
  String get msgPlayError => 'Станцията не тръгна. Опитай отново.';

  @override
  String get titleAllStations => 'Всички станции';

  @override
  String get contentDescriptionClear => 'Изчисти търсенето';

  @override
  String get contentDescriptionFavorite => 'Добави в любими';

  @override
  String get contentDescriptionUnfavorite => 'Премахни от любими';

  @override
  String get titleLegal => 'Правна информация';

  @override
  String get privacyPolicy => 'Политика за поверителност';

  @override
  String get termsOfService => 'Условия за ползване';

  @override
  String get titleAbout => 'За приложението';

  @override
  String aboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get privacyBody =>
      'Balkan Radio не събира, не съхранява и не споделя лични данни. Няма профил, няма проследяване, няма аналитика и няма реклами.\n\nЛюбими станции, активирани региони, тема и език се запазват само на това устройство.\n\nСписъците със станции и аудио потоците се изтеглят директно от сървъри на трети страни. Както при всяка интернет заявка, тези сървъри могат да видят вашия IP адрес.';

  @override
  String get termsBody =>
      'Приложението е безплатно и се предоставя във вида, в който е, без каквато и да е гаранция.\n\nВсички станции са публични интернет потоци, собственост на трети страни. Приложението не ги хоства, не ги контролира и не ги подкрепя, а тяхната достъпност и съдържание могат да се променят по всяко време.\n\nСписъците със станции се актуализират от хранилището на проекта в GitHub. Не използвайте приложението за незаконни действия.';

  @override
  String get msgStorageError => 'Промяната не се запази. Опитай отново.';

  @override
  String get msgPlaybackInterrupted => 'Връзката прекъсна. Опитай отново.';

  @override
  String get titleDesign => 'Дизайн';

  @override
  String get designClassic => 'Класика';

  @override
  String get designCyber => 'Cyberpunk';

  @override
  String get designModern => 'Modern';

  @override
  String get labelNowPlaying => 'В момента свири';

  @override
  String get labelSleepTimer => 'Таймер за сън';

  @override
  String get sleepOff => 'Изключи';

  @override
  String get sleepCloseApp => 'Затвори приложението, когато времето изтече';

  @override
  String get contentDescriptionPreviousStation => 'Предишна станция';

  @override
  String get contentDescriptionNextStation => 'Следваща станция';

  @override
  String get titleUpdate => 'Актуализиране на приложението';

  @override
  String get labelCheckForUpdate => 'Провери за нова версия';

  @override
  String get updateAvailableTitle => 'Има нова версия';

  @override
  String updateAvailableBody(String versionName) {
    return 'Нова версия: $versionName';
  }

  @override
  String get updateNow => 'Изтегли';

  @override
  String get updateLater => 'По-късно';

  @override
  String get updateDownloading => 'Изтегляне…';

  @override
  String get msgUpdateUpToDate => 'Имаш най-новата версия';

  @override
  String get msgUpdateFailed => 'Проверката не успя. Опитай отново.';

  @override
  String get msgUpdatePermissionNeeded =>
      'Разреши на Balkan Radio да инсталира приложения, после се върни тук.';

  @override
  String get msgUpdateInstallFailed =>
      'Инсталацията не се отвори. Опитай отново от Настройки.';

  @override
  String get updateInstall => 'Инсталирай';

  @override
  String get labelAutoOpenPlayer => 'Отваряй плейъра автоматично';

  @override
  String get descAutoOpenPlayer =>
      'Плейърът се отваря на цял екран, щом станцията тръгне.';

  @override
  String get labelStopButtonX => 'X вместо квадратчето за спиране';

  @override
  String get descStopButtonX =>
      'В приложението, в известието и на заключения екран.';

  @override
  String get searchNotInFavorites =>
      'Няма резултати в любимите. Избери „Всички станции“.';

  @override
  String get searchNotInRegion =>
      'Няма резултати за този регион. Избери „Всички станции“.';

  @override
  String get searchMaybeHidden =>
      'Няма резултати. Провери името или включи региона в Настройки.';

  @override
  String get labelConnecting => 'Свързване…';

  @override
  String get labelLive => 'НА ЖИВО';

  @override
  String get designAbstract => 'Абстракт';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get msgUpdateDownloadFailed =>
      'Изтеглянето не завърши. Опитай отново.';
}
