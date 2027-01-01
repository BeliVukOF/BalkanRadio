/// Brand mark: the "balkan radio" radio-wave symbol, drawn as vectors so it
/// stays crisp in every design and theme. Geometry is measured from the shipped
/// artwork (640px): dot r=35.5 at centre, arcs at r=102 and r=180, both stroked
/// 36 wide, i.e. dot radius = stroke width, arc radii = 2.9x and 5.1x the dot.
///
/// Colours come from the active [BoldPalette], so the mark fits every design.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'bold_theme.dart';

/// Draws the brand symbol: an accent dot with two concentric quarter arcs
/// radiating up and to the right.
class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({
    required this.color,
    required this.onColor,
  });

  final Color color;
  final Color onColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Proportions taken from the 640px master artwork.
    const dotR = 0.056; // 35.5 / 640
    const innerR = 0.159; // 101.9 / 640
    const outerR = 0.282; // 180.2 / 640
    const stroke = dotR * 2; // 36 / 640 measured

    // The artwork has wide empty margins. Only the square around the symbol is
    // drawn, so the mark lines up with the text next to it.
    final unit = math.min(size.width, size.height) / 0.46;
    final dot = Offset(unit * (0.3755 - 0.28), unit * (0.6211 - 0.26));

    canvas.drawCircle(dot, unit * dotR, Paint()..color = color);

    // Quarter arcs from straight-up round to straight-right: the symbol opens
    // to the top-right, exactly like the master artwork.
    final arcPaint = Paint()
      ..color = onColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * stroke
      ..strokeCap = StrokeCap.round;

    void arc(double r) {
      canvas.drawArc(
        Rect.fromCircle(center: dot, radius: unit * r),
        -math.pi / 2,
        math.pi / 2,
        false,
        arcPaint,
      );
    }

    arc(innerR);
    arc(outerR);
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.color != color || old.onColor != onColor;
}

/// Page titles: the same in every header.
TextStyle boldTitleStyle(BoldPalette palette, double fontSize) => TextStyle(
      color: palette.text,
      fontSize: fontSize,
      fontWeight: palette.neon ? FontWeight.w900 : FontWeight.w800,
      letterSpacing: palette.neon ? 0 : -1,
      height: 1.1,
    );

/// The brand symbol on its own, sized to [size].
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: BrandMarkPainter(
          color: palette.mark,
          onColor: palette.text,
        ),
      ),
    );
  }
}

/// The symbol plus the app name, for the header of the All stations screen.
///
/// [label] is the localised app name (`l10n.appName`) — the lockup never
/// hardcodes the wordmark, so it follows the system language like the rest of
/// the UI. Colours come from the active palette, so one widget serves every
/// design and both brightnesses.
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    required this.label,
    this.markSize = 32,
    this.fontSize = 30,
  });

  final String label;
  final double markSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        BrandMark(size: markSize),
        SizedBox(width: markSize * 0.32),
        Flexible(
          child: Text(
            palette.neon ? label.toUpperCase() : label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: boldTitleStyle(palette, fontSize),
          ),
        ),
      ],
    );
  }
}