// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Macedonian (`mk`).
class AppLocalizationsMk extends AppLocalizations {
  AppLocalizationsMk([String locale = 'mk']) : super(locale);

  @override
  String get appName => 'Balkan Radio';

  @override
  String get navHeaderSubtitle => 'Радио станици од Балканот';

  @override
  String get menuAllRegions => 'Региони';

  @override
  String get menuFavorites => 'Омилени';

  @override
  String get menuAlbania => 'Албанија';

  @override
  String get menuBosnia => 'Босна и Херцеговина';

  @override
  String get menuBulgaria => 'Бугарија';

  @override
  String get menuCroatia => 'Хрватска';

  @override
  String get menuGreece => 'Грција';

  @override
  String get menuMacedonia => 'Македонија';

  @override
  String get menuMontenegro => 'Црна Гора';

  @override
  String get menuSerbia => 'Србија';

  @override
  String get nowPlayingDefault => 'Ништо не свири';

  @override
  String get contentDescriptionPlay => 'Пушти';

  @override
  String get contentDescriptionPause => 'Паузирај';

  @override
  String get contentDescriptionStop => 'Стопирај';

  @override
  String get contentDescriptionBack => 'Назад';

  @override
  String get titleSettings => 'Поставки';

  @override
  String get titleEnabledRegions => 'Региони на листата';

  @override
  String get titlePerformance => 'Плеер';

  @override
  String get labelPowerSaving => 'Штедење на батеријата';

  @override
  String get descPowerSaving => 'Ги исклучува анимациите.';

  @override
  String get titleLanguage => 'Јазик';

  @override
  String get labelSelectLanguage => 'Јазик на апликацијата';

  @override
  String get titleContent => 'Станици';

  @override
  String get labelRefreshStations => 'Освежи ја листата на станици';

  @override
  String get descRefreshStations => 'Ги презема новододадените станици.';

  @override
  String msgStationsUpdated(int count) {
    return 'Листата е освежена. Број на станици: $count';
  }

  @override
  String get msgStationsUpdateFailed =>
      'Листата на станици не се освежи. Обиди се повторно.';

  @override
  String get titleAppearance => 'Изглед';

  @override
  String get labelTheme => 'Тема';

  @override
  String get themeSystem => 'Систем';

  @override
  String get themeLight => 'Светла';

  @override
  String get themeDark => 'Темна';

  @override
  String get languageSystem => 'Јазик на системот';

  @override
  String get searchHint => 'Пребарај станици или региони';

  @override
  String get noStationsFound => 'Нема резултати. Провери го името.';

  @override
  String get favoritesEmpty =>
      'Сè уште нема омилени. Допри го срцето кај станицата за да ја додадеш.';

  @override
  String get msgKeepOneRegion => 'Остави вклучен барем еден регион.';

  @override
  String get msgPlayError => 'Станицата не се вклучи. Обиди се повторно.';

  @override
  String get titleAllStations => 'Сите станици';

  @override
  String get contentDescriptionClear => 'Избриши го пребарувањето';

  @override
  String get contentDescriptionFavorite => 'Додај во омилени';

  @override
  String get contentDescriptionUnfavorite => 'Отстрани од омилени';

  @override
  String get titleLegal => 'Правни информации';

  @override
  String get privacyPolicy => 'Политика за приватност';

  @override
  String get termsOfService => 'Услови за користење';

  @override
  String get titleAbout => 'За апликацијата';

  @override
  String aboutVersion(String version) {
    return 'Верзија $version';
  }

  @override
  String get privacyBody =>
      'Balkan Radio не собира, не чува и не споделува никакви лични податоци. Нема сметка, нема следење, нема аналитика и нема рекламирање.\n\nОмилени станици, овозможени региони, тема и јазик се чуваат само на овој уред.\n\nЛистите на станици и аудио стримовите се преземаат директно од сервери на трети страни. Како и кај секое интернет барање, тие сервери можат да ја видат вашата IP адреса.';

  @override
  String get termsBody =>
      'Апликацијата е бесплатна и се нуди таква каква што е, без каква било гаранција.\n\nСите станици се јавни интернет стримови во сопственост на трети страни. Апликацијата не ги хостира, не ги контролира и не ги поддржува, а нивната достапност и содржина може да се променат во секое време.\n\nЛистите на станици се ажурираат од репозиториумот на проектот на GitHub. Не користете ја апликацијата за незаконски дејствија.';

  @override
  String get msgStorageError => 'Не се зачува. Обиди се повторно.';

  @override
  String get msgPlaybackInterrupted => 'Врската се прекина. Обиди се повторно.';

  @override
  String get titleDesign => 'Дизајн';

  @override
  String get designClassic => 'Класик';

  @override
  String get designCyber => 'Cyberpunk';

  @override
  String get designModern => 'Modern';

  @override
  String get labelNowPlaying => 'Сега свири';

  @override
  String get labelSleepTimer => 'Тајмер за спиење';

  @override
  String get sleepOff => 'Исклучи';

  @override
  String get sleepCloseApp => 'Затвори ја апликацијата кога ќе истече времето';

  @override
  String get contentDescriptionPreviousStation => 'Претходна станица';

  @override
  String get contentDescriptionNextStation => 'Следна станица';

  @override
  String get titleUpdate => 'Ажурирање на апликацијата';

  @override
  String get labelCheckForUpdate => 'Провери дали има нова верзија';

  @override
  String get updateAvailableTitle => 'Достапна е нова верзија';

  @override
  String updateAvailableBody(String versionName) {
    return 'Нова верзија: $versionName';
  }

  @override
  String get updateNow => 'Преземи';

  @override
  String get updateLater => 'Подоцна';

  @override
  String get updateDownloading => 'Се презема…';

  @override
  String get msgUpdateUpToDate => 'Ја имаш најновата верзија';

  @override
  String get msgUpdateFailed => 'Проверката не успеа. Обиди се повторно.';

  @override
  String get msgUpdatePermissionNeeded =>
      'Дозволи му на Balkan Radio да инсталира апликации, па врати се овде.';

  @override
  String get msgUpdateInstallFailed =>
      'Инсталацијата не се отвори. Обиди се повторно од Поставки.';

  @override
  String get updateInstall => 'Инсталирај';

  @override
  String get labelAutoOpenPlayer => 'Автоматски отвори го плеерот';

  @override
  String get descAutoOpenPlayer =>
      'Плеерот се отвора на цел екран штом ќе почне станицата.';

  @override
  String get labelStopButtonX => 'X наместо квадратчето за стоп';

  @override
  String get descStopButtonX =>
      'Во апликацијата, во известувањето и на заклучениот екран.';

  @override
  String get searchNotInFavorites =>
      'Нема резултати во омилените. Избери „Сите станици“.';

  @override
  String get searchNotInRegion =>
      'Нема резултати за овој регион. Избери „Сите станици“.';

  @override
  String get searchMaybeHidden =>
      'Нема резултати. Провери го името или вклучи го регионот во Поставки.';

  @override
  String get labelConnecting => 'Се поврзува…';

  @override
  String get labelLive => 'ВО ЖИВО';

  @override
  String get designAbstract => 'Апстракт';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get msgUpdateDownloadFailed =>
      'Преземањето не успеа. Обиди се повторно.';
}
