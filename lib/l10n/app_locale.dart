import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_localizations.dart';

/// Serbian in Latin script, like the strings of the app. Without the script
/// Flutter's own texts ("Back", "Close") come out in Cyrillic.
const Locale serbianLatin =
    Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn');

/// sr_Latn has no ARB of its own: it uses the Serbian strings.
const List<Locale> appSupportedLocales = [
  ...AppLocalizations.supportedLocales,
  serbianLatin,
];

/// Flutter has no Montenegrin texts for its own widgets, and Settings or any
/// dialog fails to open without them. The Serbian ones in Latin script fit.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  _MontenegrinDelegate<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _MontenegrinDelegate<CupertinoLocalizations>(GlobalCupertinoLocalizations.delegate),
  _MontenegrinDelegate<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
  ...AppLocalizations.localizationsDelegates,
];

class _MontenegrinDelegate<T> extends LocalizationsDelegate<T> {
  const _MontenegrinDelegate(this._global);

  final LocalizationsDelegate<T> _global;

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'cnr';

  @override
  Future<T> load(Locale locale) => _global.load(serbianLatin);

  @override
  bool shouldReload(_MontenegrinDelegate<T> old) => false;
}

/// The phone's first language that the app speaks; English when there is none.
Locale resolveSystemLocale(List<Locale>? wanted, Iterable<Locale> supported) {
  for (final locale in wanted ?? const <Locale>[]) {
    if (locale.languageCode == 'sr') {
      // Android has no Montenegrin, only Serbian as used in Montenegro.
      return locale.countryCode == 'ME' ? const Locale('cnr') : serbianLatin;
    }
    for (final own in AppLocalizations.supportedLocales) {
      if (own.languageCode == locale.languageCode) return own;
    }
  }
  return const Locale('en');
}

/// The languages in their own names, so everyone can find theirs.
const Map<String, String> languageNames = {
  'en': 'English',
  'sr': 'Srpski',
  'bs': 'Bosanski',
  'hr': 'Hrvatski',
  'cnr': 'Crnogorski',
  'mk': 'Македонски',
  'sq': 'Shqip',
  'bg': 'Български',
  'el': 'Ελληνικά',
};
