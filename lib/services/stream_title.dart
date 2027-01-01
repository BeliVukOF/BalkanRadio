/// A marker of Enter Zagreb's playout software.
final _prefix = RegExp(r'^ezg_', caseSensitive: false);

/// Notes of the station's own software at the end, like "[WW2]".
final _tag = RegExp(r'\s*\[[^\]]{1,6}\]$');
final _entity = RegExp(r'&(amp|quot|apos|lt|gt|#\d{1,6});');
const _entities = {
  'amp': '&',
  'quot': '"',
  'apos': "'",
  'lt': '<',
  'gt': '>',
};

/// Turns what a station sends into "Artist - Title". Null when nothing is left.
String? cleanTitle(String raw, {bool titleFirst = false}) {
  var title = raw.replaceAllMapped(_entity, (match) {
    final name = match[1]!;
    if (!name.startsWith('#')) return _entities[name]!;
    final code = int.parse(name.substring(1));
    return code <= 0x10FFFF ? String.fromCharCode(code) : '';
  });
  title = title
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceFirst(_prefix, '')
      .replaceFirst(_tag, '');
  final parts = title
      .split(' - ')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty && part != '-')
      .toList();
  // Some stations send the artist twice.
  if (parts.length > 2 && parts[0].toLowerCase() == parts[1].toLowerCase()) {
    parts.removeAt(0);
  }
  title = (titleFirst ? parts.reversed : parts).join(' - ');
  return title.isEmpty ? null : title;
}
