import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/radio_station.dart';
import '../../providers/radio_provider.dart';
import '../region_labels.dart';
import 'bold_motion.dart';
import 'bold_theme.dart';
import 'bold_widgets.dart';
import 'brand_mark.dart';

/// Full-screen player, one layout for all four designs.
class BoldNowPlaying extends StatelessWidget {
  const BoldNowPlaying({super.key});

  /// Minutes offered by the sleep timer sheet.
  static const List<int> sleepChoices = [5, 10, 15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RadioProvider>();
    final l10n = AppLocalizations.of(context);
    final palette = BoldTheme.of(context);
    final station = provider.currentStation;

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) > 300) {
            Navigator.of(context).maybePop();
          }
        },
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                children: [
                  _topBar(context, provider, l10n, palette),
                  if (station == null)
                    Expanded(
                      child: Center(
                        child: Text(
                          l10n.nowPlayingDefault,
                          style:
                              TextStyle(color: palette.textMuted, fontSize: 16),
                        ),
                      ),
                    )
                  else
                    // Landscape and other short screens have no room for the
                    // tall stack: the cover moves next to the text.
                    ...(box.maxHeight < 520
                        ? _short(context, provider, station, box)
                        : _tall(context, provider, station, box)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(
    BuildContext context,
    RadioProvider provider,
    AppLocalizations l10n,
    BoldPalette palette,
  ) =>
      Row(
        children: [
          BoldOrb(
            icon: Icons.keyboard_arrow_down_rounded,
            tooltip: l10n.contentDescriptionBack,
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              provider.isPlaying && !provider.isConnecting
                  ? l10n.labelNowPlaying
                  : '',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textMuted, fontSize: 14),
            ),
          ),
          BoldOrb(
            icon: provider.prefs.useStopX
                ? Icons.close_rounded
                : Icons.stop_rounded,
            tooltip: l10n.contentDescriptionStop,
            onPressed: () {
              provider.stop();
              Navigator.of(context).pop();
            },
          ),
        ],
      );

  List<Widget> _tall(
    BuildContext context,
    RadioProvider provider,
    RadioStation station,
    BoxConstraints box,
  ) {
    final side = math.min(box.maxWidth - 72, box.maxHeight * 0.4);
    return [
      Expanded(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _Cover(station: station, side: side, playing: provider.isPlaying),
                const SizedBox(height: 24),
                _Info(station: station, provider: provider, center: true),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      _controls(context, provider, station, compact: false),
      SizedBox(height: box.maxHeight * 0.06),
    ];
  }

  List<Widget> _short(
    BuildContext context,
    RadioProvider provider,
    RadioStation station,
    BoxConstraints box,
  ) {
    final side =
        math.min(box.maxWidth * 0.30, math.max(96.0, box.maxHeight - 160));
    return [
      Expanded(
        child: Row(
          children: [
            _Cover(station: station, side: side, playing: provider.isPlaying),
            const SizedBox(width: 24),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child:
                      _Info(station: station, provider: provider, center: false),
                ),
              ),
            ),
          ],
        ),
      ),
      _controls(context, provider, station, compact: true),
      const SizedBox(height: 8),
    ];
  }

  /// Sleep timer, previous, play or pause, next, favourite.
  Widget _controls(
    BuildContext context,
    RadioProvider provider,
    RadioStation station, {
    required bool compact,
  }) {
    final palette = BoldTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final side = compact ? 48.0 : 54.0;

    Widget button(IconData icon, String label, VoidCallback onPressed,
            {double iconSize = 30, Color? color}) =>
        BoldOrb(
          icon: icon,
          tooltip: label,
          size: side,
          iconSize: compact ? iconSize - 4 : iconSize,
          color: Colors.transparent,
          iconColor: color,
          onPressed: onPressed,
        );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          button(
            Icons.bedtime_outlined,
            l10n.labelSleepTimer,
            () => _pickSleepTimer(context, provider),
            iconSize: 25,
            color: provider.sleepActive ? palette.mark : null,
          ),
          button(
            Icons.skip_previous_rounded,
            l10n.contentDescriptionPreviousStation,
            () => provider.skip(-1),
          ),
          PlayButton(
            playing: provider.isPlaying,
            connecting: provider.isConnecting,
            size: compact ? 64 : 78,
            color: palette.abstract ? AbstractColors.coral : null,
            label: provider.isPlaying
                ? l10n.contentDescriptionPause
                : l10n.contentDescriptionPlay,
            onPressed: provider.togglePlayPause,
          ),
          button(
            Icons.skip_next_rounded,
            l10n.contentDescriptionNextStation,
            () => provider.skip(1),
          ),
          HeartButton(
            favorite: provider.prefs.isStationFavorite(station.streamUrl),
            stationName: station.name,
            size: side,
            iconSize: compact ? 21 : 25,
            color: palette.text,
            onPressed: () => _toggleFavorite(context, provider, station),
          ),
        ],
      ),
    );
  }

  Future<void> _pickSleepTimer(
      BuildContext context, RadioProvider provider) async {
    final l10n = AppLocalizations.of(context);
    final palette = BoldTheme.of(context);
    // The switch keeps whatever was chosen last time, not a reset default.
    var closeApp = provider.sleepClosesApp;
    final minutes = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.labelSleepTimer,
                          style: TextStyle(
                            color: palette.text,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SleepChip(),
                    ],
                  ),
                ),
                if (provider.sleepActive)
                  ListTile(
                    title: Text(
                      l10n.sleepOff,
                      style: TextStyle(color: palette.mark),
                    ),
                    onTap: () {
                      provider.setSleepTimer(null);
                      Navigator.pop(sheetContext);
                    },
                  ),
                for (final minutes in sleepChoices)
                  ListTile(
                    title: Text(l10n.sleepMinutes(minutes)),
                    onTap: () => Navigator.pop(sheetContext, minutes),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(l10n.sleepCloseApp),
                  value: closeApp,
                  onChanged: (value) {
                    setSheet(() => closeApp = value);
                    provider.setSleepCloseApp(value);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (minutes == null) return;
    provider.setSleepTimer(Duration(minutes: minutes), closeApp: closeApp);
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    RadioProvider provider,
    RadioStation station,
  ) async {
    try {
      await provider.toggleFavorite(station);
    } catch (error) {
      debugPrint('favourite failed: $error');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).msgStorageError)),
      );
    }
  }
}

/// The big cover. It sits a little smaller while nothing plays.
class _Cover extends StatelessWidget {
  const _Cover({
    required this.station,
    required this.side,
    required this.playing,
  });

  final RadioStation station;
  final double side;
  final bool playing;

  @override
  Widget build(BuildContext context) => AnimatedScale(
        scale: playing ? 1 : 0.92,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : BoldMotion.content,
        curve: BoldMotion.enter,
        child: CrossFade(
          child: StationTile(
            key: ValueKey(station.streamUrl),
            station: station,
            size: side,
            radius: 32,
            rings: true,
          ),
        ),
      );
}

/// Name, region and what the station is doing right now.
class _Info extends StatelessWidget {
  const _Info({
    required this.station,
    required this.provider,
    required this.center,
  });

  final RadioStation station;
  final RadioProvider provider;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final align = center ? TextAlign.center : TextAlign.start;
    final problem = provider.playbackProblem;
    final song = provider.nowPlayingTitle;
    final heard = provider.isPlaying && !provider.isConnecting;

    return Column(
      crossAxisAlignment:
          center ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
      children: [
        Text(
          station.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: align,
          style: boldTitleStyle(palette, center ? 30 : 24),
        ),
        const SizedBox(height: 4),
        Text(
          regionLabel(l10n, station.region),
          textAlign: align,
          style: TextStyle(color: palette.textMuted, fontSize: 16),
        ),
        if (song != null && song.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            song,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: align,
            style: TextStyle(
              color: palette.mark,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          alignment: center ? WrapAlignment.center : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            if (problem != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  playbackProblemText(l10n, problem),
                  textAlign: align,
                  style: TextStyle(color: palette.mark, fontSize: 15),
                ),
              )
            else if (provider.isConnecting)
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.labelConnecting,
                  style: TextStyle(color: palette.textMuted, fontSize: 15),
                ),
              )
            else if (heard)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BoldEqualizer(active: true, color: palette.mark),
                  const SizedBox(width: 8),
                  Text(
                    l10n.labelLive,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            // An empty chip would still take its spacing in the row.
            if (provider.sleepActive) const SleepChip(),
          ],
        ),
      ],
    );
  }
}
