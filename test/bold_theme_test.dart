import 'package:balkan_radio/data/station_manager.dart';
import 'package:balkan_radio/ui/bold/bold_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05));
}

void main() {
  test('monogram takes two letters, from two words or from one', () {
    expect(BoldTheme.monogram('Radio Dunav'), 'RD');
    expect(BoldTheme.monogram('Rock'), 'RO');
    expect(BoldTheme.monogram('X'), 'X');
    expect(BoldTheme.monogram('  '), '•');
  });

  final palettes = {
    for (final design in ['classic', 'modern', 'cyber', 'abstract'])
      for (final brightness in Brightness.values)
        '$design ${brightness.name}': BoldTheme.paletteFor(design, brightness),
  };

  test('every region has a colour of its own, readable on its tile', () {
    for (final MapEntry(key: name, value: palette) in palettes.entries) {
      final colors = {
        for (final region in BoldTheme.regions) palette.tileFor(region),
      };
      expect(colors, hasLength(StationManager.regions.length), reason: name);
      for (final color in colors) {
        final ratio = palette.neon
            ? contrast(color, palette.surfaceHigh)
            : contrast(color, Colors.white);
        expect(ratio, greaterThanOrEqualTo(4.5), reason: '$name $color');
      }
    }
  });

  test('a region from a newer station list still gets a colour', () {
    expect(BoldTheme.dark.tileFor('Slovenia'), BoldTheme.tiles.last);
  });

  test('text, marks and buttons are readable in all eight palettes', () {
    for (final MapEntry(key: name, value: palette) in palettes.entries) {
      expect(contrast(palette.accent, palette.onAccent),
          greaterThanOrEqualTo(4.5),
          reason: '$name: label on a filled button');
      for (final page in [palette.background, palette.surfaceHigh]) {
        for (final ink in [palette.text, palette.textMuted, palette.mark]) {
          expect(contrast(page, ink), greaterThanOrEqualTo(4.5),
              reason: '$name: $ink on $page');
        }
      }
    }
    // The mini player of Abstract is blue, its play button coral.
    expect(contrast(AbstractColors.blue, AbstractColors.cream),
        greaterThanOrEqualTo(4.5));
    expect(contrast(AbstractColors.coral, BoldTheme.abstractDark.onAccent),
        greaterThanOrEqualTo(4.5));
  });

  test('only Cyberpunk is square', () {
    for (final palette in palettes.values) {
      expect(palette.corners(26), palette.neon ? 0 : 26);
    }
    expect(BoldTheme.cyberDark.frame, isNotNull);
    expect(BoldTheme.dark.frame, isNull);
  });
}
