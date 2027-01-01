import 'package:balkan_radio/services/stream_title.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every title here was seen in a real stream.
void main() {
  const cases = {
    'ANABELA - Pice za drugare': 'ANABELA - Pice za drugare',
    'EZG_MATRODA &amp; ALEX MILLS - TAKE ME UP':
        'MATRODA & ALEX MILLS - TAKE ME UP',
    'ΠΛΟΥΤΑΡΧΟΣ - ΜΟΝΟΣ ΜΟΥ ΞΑΝΑ [WW2]': 'ΠΛΟΥΤΑΡΧΟΣ - ΜΟΝΟΣ ΜΟΥ ΞΑΝΑ',
    'Aca Lukas - Aca Lukas - Licna karta': 'Aca Lukas - Licna karta',
    '-': null,
    ' - ': null,
    '': null,
  };
  test('Banovina Light sends the song first', () {
    expect(cleanTitle('NE ZOVI MOJ BROJ - PIRATI', titleFirst: true),
        'PIRATI - NE ZOVI MOJ BROJ');
  });
  cases.forEach((raw, expected) {
    test('"$raw"', () => expect(cleanTitle(raw), expected));
  });
}
