import '../l10n/app_localizations.dart';
import '../ui/region_labels.dart';

const Map<String, String> _plainLetters = {
  'č': 'c', 'ć': 'c', 'š': 's', 'ž': 'z', 'đ': 'd', 'ë': 'e', 'ç': 'c',
  'ά': 'α', 'έ': 'ε', 'ή': 'η', 'ί': 'ι', 'ϊ': 'ι', 'ΐ': 'ι', 'ό': 'ο',
  'ύ': 'υ', 'ϋ': 'υ', 'ΰ': 'υ', 'ώ': 'ω', 'ς': 'σ', 'ѓ': 'г', 'ќ': 'к',
};

/// Text as people type it in a hurry: "Grčka" and "grcka" are the same.
String plainText(String text) => text
    .trim()
    .toLowerCase()
    .split('')
    .map((letter) => _plainLetters[letter] ?? letter)
    .join();

final Map<String, String> _regionWords = {};

/// The names of a region in every language of the app, for searching.
String regionSearchWords(String region) =>
    _regionWords[region] ??= plainText([
      region,
      for (final locale in AppLocalizations.supportedLocales)
        regionLabel(lookupAppLocalizations(locale), region),
    ].join('\n'));
