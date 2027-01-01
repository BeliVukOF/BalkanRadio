import 'package:flutter/material.dart';

/// Colours and shapes of one design in one brightness. Widgets read the active
/// one through [BoldTheme.of].
class BoldPalette {
  const BoldPalette({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.accent,
    required this.onAccent,
    required this.text,
    required this.textMuted,
    Color? mark,
    this.edge = const Color(0x00000000),
    this.neon = false,
    this.modern = false,
    this.abstract = false,
  }) : mark = mark ?? accent;

  final Color background;

  /// Sheets and dialogs.
  final Color surface;

  /// Cards, chips, buttons and the search field.
  final Color surfaceHigh;

  /// Fills only. On some designs (yellow on a light page) it is unreadable as
  /// an ink, which is what [mark] is for.
  final Color accent;
  final Color onAccent;
  final Color text;
  final Color textMuted;

  /// Accent as an ink: hearts, the station that is on, songs, errors.
  final Color mark;

  /// Line around cards, chips and the search field; transparent for none.
  final Color edge;

  /// Cyberpunk: square corners, neon frames, cut buttons.
  final bool neon;

  /// Modern: the station rows share one card.
  final bool modern;

  /// Abstract: flat Bauhaus covers instead of monograms.
  final bool abstract;

  Brightness get brightness =>
      background.computeLuminance() < 0.35 ? Brightness.dark : Brightness.light;

  /// Corner radius: every design keeps the given value, Cyberpunk is square.
  double corners(double base) => neon ? 0 : base;

  /// Border around cards and buttons; null when the design has no frames.
  Border? get frame => edge.a == 0
      ? null
      : Border.all(color: edge, width: neon ? 1.5 : 1);

  /// Hairline between two rows.
  Color get divider => text.withValues(alpha: 0.12);

  /// One colour per region, so a colour in the list means a place.
  Color tileFor(String region) {
    final colors = !neon
        ? BoldTheme.tiles
        : (brightness == Brightness.dark
            ? BoldTheme.neonTiles
            : BoldTheme.neonTilesLight);
    final index = BoldTheme.regions.indexOf(region);
    return colors[index < 0 ? colors.length - 1 : index];
  }
}

/// Fixed colours of the Abstract design: they do not change with the theme,
/// only the page around them does.
abstract final class AbstractColors {
  static const blue = Color(0xFF2B4AF2);
  static const coral = Color(0xFFF25B3B);
  static const yellow = Color(0xFFF3B71C);
  static const cream = Color(0xFFF2EDE2);
  static const ink = Color(0xFF1E1E1E);
  static const pink = Color(0xFFF27DA0);
  static const green = Color(0xFF2FA36B);
}

/// Palettes of the four designs, each in a dark and a light variant.
abstract final class BoldTheme {
  static const BoldPalette dark = BoldPalette(
    background: Color(0xFF0E0E11),
    surface: Color(0xFF17171B),
    surfaceHigh: Color(0xFF1F1F25),
    accent: Color(0xFFFF6B35),
    onAccent: Color(0xFF160F0A),
    text: Color(0xFFF6F6F8),
    textMuted: Color(0xFF9C9CA6),
  );

  /// The accent is darker than on the dark page: #FF6B35 on a light background
  /// is only 2.6:1, labels and icons need 4.5:1.
  static const BoldPalette light = BoldPalette(
    background: Color(0xFFF6F5F7),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFEDECF0),
    accent: Color(0xFFC2410C),
    onAccent: Color(0xFFFFFFFF),
    text: Color(0xFF14141A),
    textMuted: Color(0xFF5F5F6A),
    // A shade darker than the fill: letters need more contrast on a card.
    mark: Color(0xFFB53C0A),
  );

  static const BoldPalette modernDark = BoldPalette(
    background: Color(0xFF0D1B2A),
    surface: Color(0xFF122234),
    surfaceHigh: Color(0xFF16283B),
    accent: Color(0xFF6CB8F0),
    onAccent: Color(0xFF04121A),
    text: Color(0xFFEEF4FA),
    textMuted: Color(0xFF9DB0C3),
    edge: Color(0xFF2A4058),
    modern: true,
  );

  static const BoldPalette modernLight = BoldPalette(
    background: Color(0xFFE9EFF6),
    surface: Color(0xFFF6F9FC),
    surfaceHigh: Color(0xFFFFFFFF),
    accent: Color(0xFF0A5FA8),
    onAccent: Color(0xFFFFFFFF),
    text: Color(0xFF0E1C2B),
    textMuted: Color(0xFF4D6075),
    edge: Color(0xFFCFDBE8),
    modern: true,
  );

  static const BoldPalette cyberDark = BoldPalette(
    background: Color(0xFF08080F),
    surface: Color(0xFF101020),
    surfaceHigh: Color(0xFF101020),
    accent: Color(0xFFE8FF00),
    onAccent: Color(0xFF08080F),
    text: Color(0xFFF4F6FF),
    textMuted: Color(0xFF9AA0B5),
    mark: Color(0xFFFF3DA6),
    edge: Color(0x8C22D3EE),
    neon: true,
  );

  static const BoldPalette cyberLight = BoldPalette(
    background: Color(0xFFEFEDF5),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFFFFFFF),
    accent: Color(0xFFF2E600),
    onAccent: Color(0xFF0B0B12),
    text: Color(0xFF0B0B12),
    textMuted: Color(0xFF5B5B6B),
    mark: Color(0xFFC2185B),
    edge: Color(0xFF0B0B12),
    neon: true,
  );

  static const BoldPalette abstractDark = BoldPalette(
    background: Color(0xFF121212),
    surface: Color(0xFF1B1B1B),
    surfaceHigh: Color(0xFF232323),
    accent: AbstractColors.yellow,
    onAccent: Color(0xFF141414),
    text: Color(0xFFF2EDE2),
    textMuted: Color(0xFF9B968C),
    mark: AbstractColors.coral,
    abstract: true,
  );

  static const BoldPalette abstractLight = BoldPalette(
    background: Color(0xFFF2EDE2),
    surface: Color(0xFFF2EDE2),
    surfaceHigh: Color(0xFFE6E0D2),
    accent: AbstractColors.yellow,
    onAccent: Color(0xFF141414),
    text: Color(0xFF1C1B18),
    textMuted: Color(0xFF645F55),
    mark: Color(0xFFB1371C),
    abstract: true,
  );

  static BoldPalette of(BuildContext context) =>
      Theme.of(context).extension<_PaletteExt>()?.palette ??
      paletteFor('classic', Theme.of(context).brightness);

  /// The palette of a stored design name; unknown names get Classic.
  static BoldPalette paletteFor(String design, Brightness brightness) {
    final (light, dark) = switch (design) {
      'modern' => (modernLight, modernDark),
      'cyber' => (cyberLight, cyberDark),
      'abstract' => (abstractLight, abstractDark),
      _ => (BoldTheme.light, BoldTheme.dark),
    };
    return brightness == Brightness.dark ? dark : light;
  }

  /// The order of the three colour lists below.
  static const List<String> regions = [
    'Albania',
    'Bosnia',
    'Bulgaria',
    'Montenegro',
    'Greece',
    'Croatia',
    'Macedonia',
    'Serbia',
  ];

  /// Tiles with white text on them.
  static const List<Color> tiles = [
    Color(0xFFA3262B),
    Color(0xFF1F4E9C),
    Color(0xFF1D6B45),
    Color(0xFF6B5A1E),
    Color(0xFF0B6A8A),
    Color(0xFF7A2F4F),
    Color(0xFF9A4A12),
    Color(0xFF3D4A5C),
  ];

  /// Cyberpunk: frame and letters on a dark tile.
  static const List<Color> neonTiles = [
    Color(0xFFFF5F6D),
    Color(0xFF22D3EE),
    Color(0xFF3DFF7A),
    Color(0xFFE8FF00),
    Color(0xFF7CC4FF),
    Color(0xFFFF3DA6),
    Color(0xFFFF8A2B),
    Color(0xFFF4F6FF),
  ];

  /// The same on a white tile.
  static const List<Color> neonTilesLight = [
    Color(0xFFB3261E),
    Color(0xFF0E7490),
    Color(0xFF15803D),
    Color(0xFF7A6100),
    Color(0xFF1D5FAE),
    Color(0xFFC2185B),
    Color(0xFFB23C08),
    Color(0xFF0B0B12),
  ];

  /// Two-letter monogram: "Radio Dunav" -> "RD", "Rock" -> "RO".
  static String monogram(String name) {
    final words = name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '•';
    if (words.length == 1) {
      final word = words.first;
      return (word.length > 1 ? word.substring(0, 2) : word).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  static ThemeData get darkTheme => themeFor('classic', Brightness.dark);
  static ThemeData get lightTheme => themeFor('classic', Brightness.light);
  static ThemeData get cyberDarkTheme => themeFor('cyber', Brightness.dark);
  static ThemeData get cyberLightTheme => themeFor('cyber', Brightness.light);
  static ThemeData get modernDarkTheme => themeFor('modern', Brightness.dark);
  static ThemeData get modernLightTheme => themeFor('modern', Brightness.light);
  static ThemeData get abstractDarkTheme =>
      themeFor('abstract', Brightness.dark);
  static ThemeData get abstractLightTheme =>
      themeFor('abstract', Brightness.light);

  static ThemeData themeFor(String design, Brightness brightness) {
    final p = paletteFor(design, brightness);
    // Text buttons, ticks and the cursor of Material's own widgets use
    // `primary` as an ink, so it is the mark. Fills get the accent below.
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.mark,
      onPrimary: p.brightness == Brightness.dark ? p.background : Colors.white,
      secondary: p.accent,
      onSecondary: p.onAccent,
      error: brightness == Brightness.dark
          ? const Color(0xFFFF6B6B)
          : const Color(0xFFB3261E),
      onError: brightness == Brightness.dark ? Colors.black : Colors.white,
      surface: p.surface,
      onSurface: p.text,
      surfaceContainer: p.surfaceHigh,
      surfaceContainerHigh: p.surface,
      surfaceContainerHighest: p.surfaceHigh,
      onSurfaceVariant: p.textMuted,
      outline: p.textMuted,
      outlineVariant: p.divider,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(p.corners(26)),
      side: p.edge.a == 0 ? BorderSide.none : BorderSide(color: p.edge),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      extensions: [_PaletteExt(p)],
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.text,
        elevation: 0,
        centerTitle: false,
        // M3 repaints the bar with surfaceContainer as soon as a list scrolls
        // under it; on the Settings screen that read as a lighter strip
        // flashing at the top. Keep the bar identical at every scroll offset.
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(backgroundColor: p.surface, shape: shape),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(p.corners(26))),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          shape: p.neon ? const RoundedRectangleBorder() : null,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? p.onAccent : p.textMuted),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? p.accent : p.divider),
        // Yellow on a white card needs its outline to be seen at all.
        trackOutlineColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) &&
                    !(p.brightness == Brightness.light && (p.neon || p.abstract))
                ? Colors.transparent
                : p.textMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.text,
        contentTextStyle: TextStyle(color: p.background),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(p.corners(14)),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1),
    );
  }
}

/// Carries the active design palette in the [ThemeData], so widgets only need
/// [BoldTheme.of] instead of knowing which design is on.
class _PaletteExt extends ThemeExtension<_PaletteExt> {
  const _PaletteExt(this.palette);

  final BoldPalette palette;

  @override
  _PaletteExt copyWith({BoldPalette? palette}) =>
      _PaletteExt(palette ?? this.palette);

  @override
  _PaletteExt lerp(_PaletteExt? other, double t) => other ?? this;
}
