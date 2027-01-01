// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appName => 'Balkan Radio';

  @override
  String get navHeaderSubtitle => 'Ραδιόφωνο από τα Βαλκάνια';

  @override
  String get menuAllRegions => 'Περιοχές';

  @override
  String get menuFavorites => 'Αγαπημένα';

  @override
  String get menuAlbania => 'Αλβανία';

  @override
  String get menuBosnia => 'Βοσνία-Ερζεγοβίνη';

  @override
  String get menuBulgaria => 'Βουλγαρία';

  @override
  String get menuCroatia => 'Κροατία';

  @override
  String get menuGreece => 'Ελλάδα';

  @override
  String get menuMacedonia => 'Μακεδονία';

  @override
  String get menuMontenegro => 'Μαυροβούνιο';

  @override
  String get menuSerbia => 'Σερβία';

  @override
  String get nowPlayingDefault => 'Δεν παίζει τίποτα';

  @override
  String get contentDescriptionPlay => 'Παίξε';

  @override
  String get contentDescriptionPause => 'Παύση';

  @override
  String get contentDescriptionStop => 'Σταμάτα';

  @override
  String get contentDescriptionBack => 'Πίσω';

  @override
  String get titleSettings => 'Ρυθμίσεις';

  @override
  String get titleEnabledRegions => 'Περιοχές στη λίστα';

  @override
  String get titlePerformance => 'Αναπαραγωγή';

  @override
  String get labelPowerSaving => 'Εξοικονόμηση μπαταρίας';

  @override
  String get descPowerSaving => 'Απενεργοποιεί τα εφέ κίνησης.';

  @override
  String get titleLanguage => 'Γλώσσα';

  @override
  String get labelSelectLanguage => 'Γλώσσα εφαρμογής';

  @override
  String get titleContent => 'Σταθμοί';

  @override
  String get labelRefreshStations => 'Ανανέωση λίστας σταθμών';

  @override
  String get descRefreshStations =>
      'Φέρνει τους σταθμούς που προστέθηκαν πρόσφατα.';

  @override
  String msgStationsUpdated(int count) {
    return 'Η λίστα ανανεώθηκε. Σταθμοί: $count';
  }

  @override
  String get msgStationsUpdateFailed =>
      'Η λίστα σταθμών δεν ανανεώθηκε. Δοκίμασε ξανά.';

  @override
  String get titleAppearance => 'Εμφάνιση';

  @override
  String get labelTheme => 'Θέμα';

  @override
  String get themeSystem => 'Σύστημα';

  @override
  String get themeLight => 'Φωτεινό';

  @override
  String get themeDark => 'Σκοτεινό';

  @override
  String get languageSystem => 'Γλώσσα συστήματος';

  @override
  String get searchHint => 'Αναζήτηση σταθμών ή περιοχών';

  @override
  String get noStationsFound => 'Κανένα αποτέλεσμα. Έλεγξε το όνομα.';

  @override
  String get favoritesEmpty =>
      'Δεν υπάρχουν αγαπημένα ακόμη. Πάτησε την καρδιά δίπλα σε έναν σταθμό για να τον προσθέσεις.';

  @override
  String get msgKeepOneRegion => 'Άφησε ενεργή τουλάχιστον μία περιοχή.';

  @override
  String get msgPlayError => 'Ο σταθμός δεν ξεκίνησε. Δοκίμασε ξανά.';

  @override
  String get titleAllStations => 'Όλοι οι σταθμοί';

  @override
  String get contentDescriptionClear => 'Καθαρισμός αναζήτησης';

  @override
  String get contentDescriptionFavorite => 'Προσθήκη στα αγαπημένα';

  @override
  String get contentDescriptionUnfavorite => 'Αφαίρεση από τα αγαπημένα';

  @override
  String get titleLegal => 'Νομικές πληροφορίες';

  @override
  String get privacyPolicy => 'Πολιτική απορρήτου';

  @override
  String get termsOfService => 'Όροι χρήσης';

  @override
  String get titleAbout => 'Σχετικά με την εφαρμογή';

  @override
  String aboutVersion(String version) {
    return 'Έκδοση $version';
  }

  @override
  String get privacyBody =>
      'Το Balkan Radio δεν συλλέγει, δεν αποθηκεύει και δεν κοινοποιεί προσωπικά δεδομένα. Δεν υπάρχει λογαριασμός, παρακολούθηση, αναλυτικά στοιχεία ή διαφημίσεις.\n\nΤα αγαπημένα, οι ενεργές περιοχές, το θέμα και η γλώσσα αποθηκεύονται μόνο σε αυτή τη συσκευή.\n\nΟι λίστες σταθμών και οι ροές ήχου λαμβάνονται απευθείας από διακομιστές τρίτων. Όπως σε κάθε αίτημα στο διαδίκτυο, οι διακομιστές αυτοί μπορούν να δουν τη διεύθυνση IP σας.';

  @override
  String get termsBody =>
      'Η εφαρμογή είναι δωρεάν και παρέχεται ως έχει, χωρίς καμία εγγύηση.\n\nΌλοι οι σταθμοί είναι δημόσιες ροές στο διαδίκτυο που ανήκουν σε τρίτους. Η εφαρμογή δεν τους φιλοξενεί, δεν τους ελέγχει και δεν τους υποστηρίζει, και η διαθεσιμότητα ή το περιεχόμενό τους μπορεί να αλλάξει ανά πάσα στιγμή.\n\nΟι λίστες σταθμών ενημερώνονται από το αποθετήριο του έργου στο GitHub. Μην χρησιμοποιείτε την εφαρμογή για παράνομες ενέργειες.';

  @override
  String get msgStorageError => 'Δεν αποθηκεύτηκε. Δοκίμασε ξανά.';

  @override
  String get msgPlaybackInterrupted => 'Η σύνδεση διακόπηκε. Δοκίμασε ξανά.';

  @override
  String get titleDesign => 'Σχεδιασμός';

  @override
  String get designClassic => 'Κλασικό';

  @override
  String get designCyber => 'Cyberpunk';

  @override
  String get designModern => 'Modern';

  @override
  String get labelNowPlaying => 'Παίζει τώρα';

  @override
  String get labelSleepTimer => 'Χρονοδιακόπτης ύπνου';

  @override
  String get sleepOff => 'Απενεργοποίηση';

  @override
  String get sleepCloseApp => 'Κλείσιμο της εφαρμογής όταν λήξει ο χρόνος';

  @override
  String get contentDescriptionPreviousStation => 'Προηγούμενος σταθμός';

  @override
  String get contentDescriptionNextStation => 'Επόμενος σταθμός';

  @override
  String get titleUpdate => 'Ενημέρωση εφαρμογής';

  @override
  String get labelCheckForUpdate => 'Έλεγχος για νέα έκδοση';

  @override
  String get updateAvailableTitle => 'Υπάρχει νέα έκδοση';

  @override
  String updateAvailableBody(String versionName) {
    return 'Νέα έκδοση: $versionName';
  }

  @override
  String get updateNow => 'Λήψη';

  @override
  String get updateLater => 'Αργότερα';

  @override
  String get updateDownloading => 'Γίνεται λήψη…';

  @override
  String get msgUpdateUpToDate => 'Έχεις την πιο πρόσφατη έκδοση';

  @override
  String get msgUpdateFailed => 'Ο έλεγχος δεν ολοκληρώθηκε. Δοκίμασε ξανά.';

  @override
  String get msgUpdatePermissionNeeded =>
      'Επίτρεψε στο Balkan Radio να εγκαθιστά εφαρμογές και γύρισε εδώ.';

  @override
  String get msgUpdateInstallFailed =>
      'Η εγκατάσταση δεν άνοιξε. Δοκίμασε ξανά από τις Ρυθμίσεις.';

  @override
  String get updateInstall => 'Εγκατάσταση';

  @override
  String get labelAutoOpenPlayer => 'Αυτόματο άνοιγμα του πλέιερ';

  @override
  String get descAutoOpenPlayer =>
      'Το πλέιερ πλήρους οθόνης ανοίγει μόλις ξεκινήσει ο σταθμός.';

  @override
  String get labelStopButtonX => 'X αντί για το τετράγωνο διακοπής';

  @override
  String get descStopButtonX =>
      'Στην εφαρμογή, στην ειδοποίηση και στην κλειδωμένη οθόνη.';

  @override
  String get searchNotInFavorites =>
      'Κανένα αποτέλεσμα στα αγαπημένα. Διάλεξε «Όλοι οι σταθμοί».';

  @override
  String get searchNotInRegion =>
      'Κανένα αποτέλεσμα σε αυτή την περιοχή. Διάλεξε «Όλοι οι σταθμοί».';

  @override
  String get searchMaybeHidden =>
      'Κανένα αποτέλεσμα. Έλεγξε το όνομα ή ενεργοποίησε την περιοχή στις Ρυθμίσεις.';

  @override
  String get labelConnecting => 'Σύνδεση…';

  @override
  String get labelLive => 'ΖΩΝΤΑΝΑ';

  @override
  String get designAbstract => 'Αφηρημένο';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes λεπτά';
  }

  @override
  String get msgUpdateDownloadFailed =>
      'Η λήψη δεν ολοκληρώθηκε. Δοκίμασε ξανά.';
}
