import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/radio_station.dart';
import '../../providers/radio_provider.dart';
import '../../services/audio_handler.dart' show PlaybackProblem;
import 'abstract.dart';
import 'bold_motion.dart';
import 'bold_theme.dart';

/// What the listener reads when a station went quiet by itself.
String playbackProblemText(AppLocalizations l10n, PlaybackProblem problem) =>
    switch (problem) {
      PlaybackProblem.notStarted => l10n.msgPlayError,
      PlaybackProblem.dropped => l10n.msgPlaybackInterrupted,
    };

/// Icon button: round, or square in Cyberpunk.
class BoldOrb extends StatelessWidget {
  const BoldOrb({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 48,
    this.color,
    this.iconColor,
    this.iconSize = 24,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;

  /// Defaults to the card colour with the design's frame. Any other colour,
  /// transparent included, is drawn without a frame.
  final Color? color;
  final Color? iconColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    final side = color == null && palette.frame != null
        ? palette.frame!.top
        : BorderSide.none;
    final orb = SizedBox.square(
      dimension: size,
      child: Material(
        color: color ?? palette.surfaceHigh,
        shape: palette.neon
            ? RoundedRectangleBorder(side: side)
            : CircleBorder(side: side),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: _SwitchingIcon(
            icon,
            size: iconSize,
            color: iconColor ?? palette.text,
          ),
        ),
      ),
    );
    // Tooltip is announced as a description, not a name, so screen readers
    // still say "button". The same string is the control's label.
    final name = tooltip;
    if (name == null) return orb;
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      child: Semantics(button: true, label: name, child: orb),
    );
  }
}

/// Swaps one icon for another with a short cross-fade.
class _SwitchingIcon extends StatelessWidget {
  const _SwitchingIcon(this.icon, {required this.size, required this.color});

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BoldMotion.micro,
        switchInCurve: BoldMotion.enter,
        switchOutCurve: BoldMotion.exit,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.82, end: 1).animate(animation),
            child: child,
          ),
        ),
        child: Icon(
          icon,
          key: ValueKey<IconData>(icon),
          size: size,
          color: color,
        ),
      );
}

/// The filled play/pause button. A ring runs inside it while the station is
/// connecting; tapping then calls the attempt off.
class PlayButton extends StatelessWidget {
  const PlayButton({
    super.key,
    required this.playing,
    required this.connecting,
    this.size = 48,
    this.label,
    this.onPressed,
    this.color,
    this.iconColor,
  });

  final bool playing;
  final bool connecting;
  final double size;
  final String? label;

  /// Null inside a station row, where the whole row is the button.
  final VoidCallback? onPressed;
  final Color? color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    final ink = iconColor ?? palette.onAccent;
    final face = Material(
      color: color ?? palette.accent,
      shape: palette.neon ? null : const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _SwitchingIcon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: size * 0.56,
              color: ink,
            ),
            if (connecting && !MediaQuery.disableAnimationsOf(context))
              SizedBox.square(
                dimension: size * 0.8,
                child: CircularProgressIndicator(
                  strokeWidth: size * 0.045,
                  color: ink,
                ),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      label: label,
      child: SizedBox.square(
        dimension: size,
        child: palette.neon
            ? ClipPath(clipper: _CutCornerClipper(size * 0.25), child: face)
            : face,
      ),
    );
  }
}

class _CutCornerClipper extends CustomClipper<Path> {
  const _CutCornerClipper(this.cut);

  final double cut;

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height - cut)
    ..lineTo(size.width - cut, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant _CutCornerClipper old) => old.cut != cut;
}


/// Heart that dips and springs back when it changes.
class HeartButton extends StatefulWidget {
  const HeartButton({
    super.key,
    required this.favorite,
    required this.stationName,
    required this.onPressed,
    this.size = 48,
    this.iconSize = 22,
    this.color,
  });

  final bool favorite;
  final String stationName;
  final VoidCallback onPressed;
  final double size;
  final double iconSize;

  /// Colour of the empty heart; muted by default.
  final Color? color;

  @override
  State<HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<HeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: BoldMotion.screen, value: 1);

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(begin: 1, end: 0.8)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: 0.8, end: 1)
          .chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 70,
    ),
  ]).animate(_controller);

  @override
  void didUpdateWidget(HeartButton old) {
    super.didUpdateWidget(old);
    // Another station in the same place is not a tap on the heart.
    if (old.favorite == widget.favorite ||
        old.stationName != widget.stationName ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final action = widget.favorite
        ? l10n.contentDescriptionUnfavorite
        : l10n.contentDescriptionFavorite;
    return ScaleTransition(
      scale: _scale,
      child: BoldOrb(
        icon: widget.favorite
            ? Icons.favorite_rounded
            : Icons.favorite_border_rounded,
        tooltip: '$action: ${widget.stationName}',
        size: widget.size,
        iconSize: widget.iconSize,
        color: Colors.transparent,
        iconColor: widget.favorite
            ? palette.mark
            : (widget.color ?? palette.textMuted),
        onPressed: widget.onPressed,
      ),
    );
  }
}

/// The cover of a station: two letters on the colour of its region, or a flat
/// drawing in Abstract. The name stands next to it, so it is not read out.
class StationTile extends StatelessWidget {
  const StationTile({
    super.key,
    required this.station,
    this.size = 56,
    this.radius = 18,
    this.rings = false,
  });

  final RadioStation station;
  final double size;
  final double radius;

  /// Concentric rings around the letters, for the big cover in the player.
  final bool rings;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    if (palette.abstract) {
      return AbstractArtwork(name: station.name, size: size, radius: radius);
    }
    final tile = palette.tileFor(station.region);
    final ink = palette.neon ? tile : Colors.white;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: palette.neon ? palette.surfaceHigh : tile,
          borderRadius: BorderRadius.circular(palette.corners(radius)),
          border: palette.neon ? Border.all(color: tile, width: 1.5) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: rings ? _RingsPainter(ink.withValues(alpha: 0.12)) : null,
          child: Center(
            child: Text(
              BoldTheme.monogram(station.name),
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w800,
                fontSize: size * (rings ? 0.24 : 0.30),
                // Classic sets its letters in a serif face.
                fontFamily: palette.neon || palette.modern ? null : 'serif',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final share in const [0.24, 0.33, 0.42]) {
      canvas.drawCircle(size.center(Offset.zero), size.width * share, paint);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.color != color;
}

/// Bars that move while a station is heard. They are drawn, not measured.
class BoldEqualizer extends StatefulWidget {
  const BoldEqualizer({
    super.key,
    required this.active,
    required this.color,
    this.height = 16,
  });

  final bool active;
  final Color color;
  final double height;

  @override
  State<BoldEqualizer> createState() => _BoldEqualizerState();
}

class _BoldEqualizerState extends State<BoldEqualizer>
    with SingleTickerProviderStateMixin {
  static const int _bars = 4;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(BoldEqualizer old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final move = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (move == _controller.isAnimating) return;
    if (move) {
      _controller.repeat();
    } else {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _barHeight(int i) {
    if (!widget.active) return widget.height * 0.25;
    final phase = _controller.value * 2 * math.pi + i * 1.7;
    return widget.height * (0.3 + 0.7 * (0.5 + 0.5 * math.sin(phase)));
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < _bars; i++)
                Container(
                  width: 3,
                  height: _barHeight(i),
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 2),
                  color: widget.color,
                ),
            ],
          ),
        ),
      );
}

/// Fades and slightly lifts the child when the key changes, so switching
/// stations reads as a transition instead of a hard cut.
class CrossFade extends StatelessWidget {
  const CrossFade({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedSwitcher(
      duration: BoldMotion.content,
      switchInCurve: BoldMotion.enter,
      switchOutCurve: BoldMotion.exit,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Scales and fades a page as it enters. Used for the player so opening it
/// feels like moving into the music instead of a hard cut.
class FadeThroughPageRoute<T> extends PageRouteBuilder<T> {
  FadeThroughPageRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: BoldMotion.screen,
          reverseTransitionDuration: BoldMotion.screenReverse,
          pageBuilder: (context, animation, secondary) => builder(context),
          transitionsBuilder: (context, animation, secondary, child) {
            return FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                ),
                child: child,
              ),
            );
          },
        );
}


/// One station in the list. The whole row plays it; only the station that is
/// on gets a filled button, so it is found at a glance.
class BoldStationRow extends StatelessWidget {
  const BoldStationRow({
    super.key,
    required this.station,
    required this.subtitle,
    required this.current,
    required this.playing,
    required this.connecting,
    required this.favorite,
    required this.last,
    required this.onPlay,
    required this.onFavorite,
  });

  final RadioStation station;
  final String subtitle;

  /// The station in the player, playing or not.
  final bool current;
  final bool playing;
  final bool connecting;
  final bool favorite;

  /// Last row: no line under it.
  final bool last;
  final VoidCallback onPlay;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(palette.corners(18));
    final action =
        playing ? l10n.contentDescriptionPause : l10n.contentDescriptionPlay;

    final row = Material(
      color: current ? palette.mark.withValues(alpha: 0.10) : Colors.transparent,
      borderRadius: radius,
      child: Stack(
        children: [
          // Behind the row, so the heart stays a button of its own.
          Positioned.fill(
            child: Semantics(
              button: true,
              selected: current,
              label: '$action: ${station.name}, $subtitle',
              child: InkWell(onTap: onPlay, borderRadius: radius),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            child: Row(
              children: [
                Expanded(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Row(
                        children: [
                          StationTile(station: station),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  station.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color:
                                        current ? palette.mark : palette.text,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.textMuted,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                HeartButton(
                  favorite: favorite,
                  stationName: station.name,
                  onPressed: onFavorite,
                ),
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: current
                        ? PlayButton(
                            playing: playing,
                            connecting: connecting,
                            size: 40,
                          )
                        : SizedBox.square(
                            dimension: 40,
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: palette.textMuted,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // Classic has no lines between its rows.
    final lines = palette.modern || palette.neon || palette.abstract;
    if (!lines) return row;
    return Column(
      children: [
        row,
        if (!last)
          Divider(
            height: 1,
            indent: palette.abstract ? 78 : 8,
            endIndent: 8,
          ),
      ],
    );
  }
}

/// One line of text that scrolls sideways when it does not fit into the
/// space it was given: the news ticker. Short text never moves.
///
/// The text is drawn twice, one period apart, so when the first copy leaves
/// on the left the second one takes its place on the same pixels: the loop
/// has no visible seam.
class BoldMarquee extends StatefulWidget {
  const BoldMarquee({
    super.key,
    required this.text,
    required this.style,
  });

  final String text;
  final TextStyle style;

  @override
  State<BoldMarquee> createState() => _BoldMarqueeState();
}

class _BoldMarqueeState extends State<BoldMarquee>
    with SingleTickerProviderStateMixin {
  /// Pixels per second: fast enough to read, slow enough to follow.
  static const double _speed = 30;

  /// Empty space between the two copies of the text.
  static const double _gap = 36;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );

  String? _measuredText;
  TextStyle? _measuredStyle;
  TextScaler? _measuredScaler;
  double _textWidth = 0;
  double _textHeight = 0;

  @override
  void didUpdateWidget(covariant BoldMarquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      // A new song starts from the left, not from the middle of the line.
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Measures the text once per text change, not on every rebuild.
  void _measure() {
    final scaler = MediaQuery.textScalerOf(context);
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    if (_measuredText == widget.text &&
        _measuredStyle == style &&
        _measuredScaler == scaler) {
      return;
    }
    _measuredScaler = scaler;
    _measuredText = widget.text;
    _measuredStyle = style;
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    _textWidth = painter.width;
    _textHeight = painter.height;
  }

  @override
  Widget build(BuildContext context) {
    _measure();
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        // It fits, or the system "remove animations" setting is on.
        if (!maxWidth.isFinite ||
            _textWidth <= maxWidth ||
            MediaQuery.disableAnimationsOf(context)) {
          if (_controller.isAnimating) _controller.stop();
          return Text(
            widget.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: widget.style,
          );
        }
        // One period = the text plus the gap behind it.
        final period = _textWidth + _gap;
        final seconds = (period / _speed).clamp(8.0, 40.0);
        final duration = Duration(milliseconds: (seconds * 1000).round());
        if (_controller.duration != duration) {
          _controller.stop();
          _controller.duration = duration;
        }
        if (!_controller.isAnimating) {
          _controller.repeat();
        }
        final line = Text(
          widget.text,
          maxLines: 1,
          softWrap: false,
          style: widget.style,
        );
        return ClipRect(
          child: SizedBox(
            height: _textHeight,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: 0,
              maxWidth: double.infinity,
              minHeight: 0,
              maxHeight: double.infinity,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Transform.translate(
                  offset: Offset(-period * _controller.value, 0),
                  child: child,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    line,
                    const SizedBox(width: _gap),
                    // Read out once, not twice.
                    ExcludeSemantics(child: line),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


/// Card above the navigation bar; tap opens the full player.
class BoldMiniPlayer extends StatelessWidget {
  const BoldMiniPlayer({
    super.key,
    required this.station,
    required this.subtitle,
    required this.playing,
    this.connecting = false,
    this.problem,
    required this.useStopX,
    required this.nowPlayingTitle,
    required this.onOpen,
    required this.onPlay,
    required this.onStop,
  });

  final RadioStation station;
  final String subtitle;
  final bool playing;
  final bool connecting;
  final PlaybackProblem? problem;

  /// X instead of the square stop button: the same choice the full player
  /// and the media notification use.
  final bool useStopX;

  /// Song title of the current station, when it publishes one. Shown instead
  /// of the region while the station plays.
  final String? nowPlayingTitle;

  final VoidCallback onOpen;
  final VoidCallback onPlay;

  /// Stops the stream and clears the player.
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    final l10n = AppLocalizations.of(context);
    // Abstract: solid blue, the one saturated surface on the page.
    final blue = palette.abstract;
    final text = blue ? AbstractColors.cream : palette.text;
    final muted = blue ? AbstractColors.cream : palette.textMuted;
    final mark = blue ? AbstractColors.cream : palette.mark;
    final radius = BorderRadius.circular(palette.corners(22));

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Material(
        color: blue ? AbstractColors.blue : palette.surfaceHigh,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: palette.frame?.top ?? BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                StationTile(station: station, size: 48, radius: 14),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        station.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      _status(l10n, muted, mark),
                    ],
                  ),
                ),
                SleepChip(color: blue ? AbstractColors.cream : null),
                BoldOrb(
                  icon: useStopX ? Icons.close_rounded : Icons.stop_rounded,
                  tooltip: '${l10n.contentDescriptionStop}: ${station.name}',
                  color: Colors.transparent,
                  iconColor: muted,
                  onPressed: onStop,
                ),
                PlayButton(
                  playing: playing,
                  connecting: connecting,
                  label: '${playing ? l10n.contentDescriptionPause : l10n.contentDescriptionPlay}: ${station.name}',
                  color: blue ? AbstractColors.cream : null,
                  iconColor: blue ? AbstractColors.ink : null,
                  onPressed: onPlay,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The second line: trouble first, then the song, then the region.
  Widget _status(AppLocalizations l10n, Color muted, Color mark) {
    final trouble = problem;
    if (trouble != null) {
      return Semantics(
        liveRegion: true,
        child: Text(
          playbackProblemText(l10n, trouble),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: mark, fontSize: 13),
        ),
      );
    }
    final song = nowPlayingTitle;
    if (playing && !connecting && song != null && song.isNotEmpty) {
      return BoldMarquee(
        text: song,
        style: TextStyle(color: mark, fontSize: 13),
      );
    }
    return Text(
      connecting ? l10n.labelConnecting : subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: muted, fontSize: 13),
    );
  }
}

/// Bottom bar: stations, regions, favourites and settings.
class BoldNavBar extends StatelessWidget {
  const BoldNavBar({
    super.key,
    required this.index,
    required this.labels,
    required this.onSelect,
  });

  final int index;
  final List<String> labels;
  final ValueChanged<int> onSelect;

  static const List<IconData> _icons = [
    Icons.radio_outlined,
    Icons.public_outlined,
    Icons.favorite_border_rounded,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    final line = palette.frame?.top.color ??
        (palette.abstract ? palette.divider : Colors.transparent);
    return Container(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: line))),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(child: _item(context, palette, i)),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, BoldPalette palette, int i) {
    final active = i == index;
    // Abstract shows the active page as a yellow pill, the others as colour.
    final pill = active && palette.abstract;
    final color = !active
        ? palette.textMuted
        : (palette.abstract ? palette.text : palette.mark);
    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        onTap: () => onSelect(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 28,
                decoration: BoxDecoration(
                  color: pill ? palette.accent : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _icons[i],
                  size: 22,
                  color: pill ? palette.onAccent : color,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                labels[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.3),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What is left of the sleep timer: "4:07", or "1:05:00" from an hour up.
String formatSleepRemaining(Duration left) {
  String two(int value) => (value % 60).toString().padLeft(2, '0');
  return left.inHours > 0
      ? '${left.inHours}:${two(left.inMinutes)}:${two(left.inSeconds)}'
      : '${left.inMinutes}:${two(left.inSeconds)}';
}

/// Remaining sleep-timer time, ticking once a second; invisible when unarmed.
class SleepChip extends StatefulWidget {
  const SleepChip({super.key, this.color});

  /// Ink on a coloured card; the palette's mark otherwise.
  final Color? color;

  @override
  State<SleepChip> createState() => SleepChipState();
}

class SleepChipState extends State<SleepChip> {
  RadioProvider? _provider;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // No per-second wake-up while nothing is armed: the ticker only exists
    // between arming the sleep timer and cancelling it.
    _provider = context.read<RadioProvider>()..addListener(_syncTicker);
    _syncTicker();
  }

  void _syncTicker() {
    final armed = _provider?.sleepActive ?? false;
    if (armed && _tick == null) {
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!armed && _tick != null) {
      _tick!.cancel();
      _tick = null;
    }
  }

  @override
  void dispose() {
    _provider?.removeListener(_syncTicker);
    _tick?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final left = context.watch<RadioProvider>().sleepRemaining;
    if (left == null) return const SizedBox.shrink();
    final color = widget.color ?? BoldTheme.of(context).mark;
    return Semantics(
      label: AppLocalizations.of(context).labelSleepTimer,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bedtime_outlined, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            formatSleepRemaining(left),
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
