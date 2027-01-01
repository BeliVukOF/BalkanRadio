import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/radio_station.dart';
import '../../providers/radio_provider.dart';
import '../../data/station_search.dart';
import '../region_labels.dart';
import '../screens/settings_screen.dart';
import 'bold_now_playing.dart';
import 'abstract.dart';
import 'bold_theme.dart';
import 'bold_widgets.dart';
import 'brand_mark.dart';

/// The app: three tabs, the mini player and the navigation bar.
class BoldHome extends StatefulWidget {
  const BoldHome({super.key});

  @override
  State<BoldHome> createState() => _BoldHomeState();
}

class _BoldHomeState extends State<BoldHome> {
  int _tab = 0;
  String? _region;
  final TextEditingController _search = TextEditingController();

  bool _playerOpen = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _toggleFavorite(
      RadioProvider provider, RadioStation station) async {
    try {
      await provider.toggleFavorite(station);
    } catch (error) {
      debugPrint('favourite failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).msgStorageError)),
      );
    }
  }

  Future<void> _play(
    RadioProvider provider,
    RadioStation station,
    List<RadioStation> list,
  ) async {
    final sameStation = provider.currentStation == station;
    if (sameStation && provider.isPlaying) {
      await provider.togglePlayPause();
      return;
    }
    final started = await provider.playStation(station, queue: list);
    // Connecting can take a while. Whoever opened Settings or a dialog in the
    // meantime stays there.
    if (!started ||
        sameStation ||
        !mounted ||
        !provider.autoOpenPlayer ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return;
    }
    _openPlayer();
  }

  /// Pushed once: a second tap while it is open would stack copies.
  void _openPlayer() {
    if (_playerOpen) return;
    _playerOpen = true;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context)
        .push(
            FadeThroughPageRoute<void>(builder: (_) => const BoldNowPlaying()))
        .whenComplete(() => _playerOpen = false);
  }

  void _clearSearch() {
    _search.clear();
    context.read<RadioProvider>().setSearchQuery('');
  }

  /// Back undoes the last narrowing of the list before it leaves the app.
  void _goBack() {
    if (_search.text.isNotEmpty) {
      _clearSearch();
    } else {
      setState(() {
        if (_tab == 0) _region = null;
        _tab = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RadioProvider>();
    final l10n = AppLocalizations.of(context);
    final station = provider.currentStation;
    // The region may have been switched off in Settings since it was picked.
    if (!provider.enabledRegions.contains(_region)) _region = null;

    return PopScope(
      canPop: _tab == 0 && _region == null && provider.searchQuery.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          // On a wide screen the rows would stretch until the name and the
          // buttons are far apart, so the content stays in a middle column.
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                children: [
                  Expanded(
                    child: _tab == 1
                        ? _regions(provider, l10n)
                        : _stations(provider, l10n, favoritesOnly: _tab == 2),
                  ),
                  if (station != null)
                    BoldMiniPlayer(
                      station: station,
                      subtitle: regionLabel(l10n, station.region),
                      playing: provider.isPlaying,
                      connecting: provider.isConnecting,
                      problem: provider.playbackProblem,
                      useStopX: provider.useStopX,
                      nowPlayingTitle: provider.nowPlayingTitle,
                      onOpen: _openPlayer,
                      onPlay: provider.togglePlayPause,
                      onStop: provider.stop,
                    ),
                  BoldNavBar(
                    index: _tab,
                    labels: [
                      l10n.titleAllStations,
                      l10n.menuAllRegions,
                      l10n.menuFavorites,
                      l10n.titleSettings,
                    ],
                    onSelect: (index) {
                      // Settings is a page of its own, not a tab.
                      if (index == 3) {
                        _openSettings();
                        return;
                      }
                      setState(() => _tab = index);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(AppLocalizations l10n, {required bool compact}) {
    final palette = BoldTheme.of(context);
    final size = compact ? 24.0 : 30.0;
    if (_tab == 0) {
      return Semantics(
        header: true,
        child: BrandLockup(
          label: l10n.appName,
          markSize: compact ? 26 : 32,
          fontSize: size,
        ),
      );
    }
    final title = _tab == 1 ? l10n.menuAllRegions : l10n.menuFavorites;
    return Semantics(
      header: true,
      child: Text(
        palette.neon ? title.toUpperCase() : title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: boldTitleStyle(palette, size),
      ),
    );
  }

  /// The enabled regions in the order of the alphabet the listener reads.
  List<(String, String)> _sortedRegions(
          RadioProvider provider, AppLocalizations l10n) =>
      [
        for (final region in provider.enabledRegions)
          (region, regionLabel(l10n, region)),
      ]..sort((a, b) => plainText(a.$2).compareTo(plainText(b.$2)));

  Widget _chips(RadioProvider provider, AppLocalizations l10n,
          {required bool compact}) =>
      SizedBox(
        height: 40,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 20),
          children: [
            _Chip(
              label: l10n.titleAllStations,
              selected: _region == null,
              onTap: () => setState(() => _region = null),
            ),
            for (final (region, label) in _sortedRegions(provider, l10n))
              _Chip(
                label: label,
                selected: _region == region,
                onTap: () => setState(() => _region = region),
              ),
          ],
        ),
      );

  Widget _stations(RadioProvider provider, AppLocalizations l10n,
      {required bool favoritesOnly}) {
    final stations = provider.getFilteredStations(
      region: favoritesOnly ? null : _region,
      isFavoritesOnly: favoritesOnly,
    );
    // The layout follows the height of the screen, not the height that is left
    // over. The keyboard takes half of the screen when it opens, and a header
    // that changes its shape between the two would rebuild the search field:
    // the field loses its focus, so the keyboard closes the moment it opens.
    final compact = MediaQuery.sizeOf(context).height < 520;
    final search = _SearchField(
      controller: _search,
      hint: l10n.searchHint,
      clearLabel: l10n.contentDescriptionClear,
      onChanged: provider.setSearchQuery,
      onClear: _clearSearch,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Short screens get one row: title, search, chips.
        if (compact)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: [
                Expanded(child: _title(l10n, compact: true)),
                const SizedBox(width: 16),
                SizedBox(width: 260, child: search),
                if (!favoritesOnly) ...[
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 240,
                    child: _chips(provider, l10n, compact: true),
                  ),
                ],
              ],
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: _title(l10n, compact: false),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: search,
          ),
          const SizedBox(height: 12),
          if (!favoritesOnly) _chips(provider, l10n, compact: false),
        ],
        SizedBox(
          height: compact ? 2 : 10,
          child: provider.isLoading
              ? Align(
                  alignment: Alignment.bottomCenter,
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: BoldTheme.of(context).mark,
                    backgroundColor: Colors.transparent,
                  ),
                )
              : null,
        ),
        Expanded(
          child: stations.isEmpty
              ? _empty(provider, l10n, favoritesOnly: favoritesOnly)
              : _listCard(
                  ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    itemCount: stations.length,
                    itemBuilder: (context, index) {
                      final station = stations[index];
                      final current = provider.currentStation == station;
                      return BoldStationRow(
                        station: station,
                        subtitle: regionLabel(l10n, station.region),
                        current: current,
                        playing: current && provider.isPlaying,
                        connecting: current && provider.isConnecting,
                        favorite:
                            provider.prefs.isStationFavorite(station.streamUrl),
                        last: index == stations.length - 1,
                        onPlay: () => _play(provider, station, stations),
                        onFavorite: () => _toggleFavorite(provider, station),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  /// Says why the list is empty and what to do about it.
  Widget _empty(RadioProvider provider, AppLocalizations l10n,
      {required bool favoritesOnly}) {
    if (provider.allStations.isEmpty) return const SizedBox.shrink();
    final searching = provider.searchQuery.trim().isNotEmpty;
    final String message;
    if (favoritesOnly) {
      message = searching ? l10n.searchNotInFavorites : l10n.favoritesEmpty;
    } else if (_region != null) {
      message = l10n.searchNotInRegion;
    } else if (provider.enabledRegions.length <
        provider.availableRegions.length) {
      message = l10n.searchMaybeHidden;
    } else {
      message = l10n.noStationsFound;
    }
    return Align(
      alignment: const Alignment(0, -0.5),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: BoldTheme.of(context).textMuted,
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  /// Modern draws the station rows on one card.
  Widget _listCard(Widget list) {
    final palette = BoldTheme.of(context);
    if (!palette.modern) return list;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: palette.surfaceHigh,
        borderRadius: BorderRadius.circular(24),
        border: palette.frame,
      ),
      clipBehavior: Clip.antiAlias,
      child: list,
    );
  }

  Widget _regions(RadioProvider provider, AppLocalizations l10n) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: _title(l10n, compact: false),
        ),
        Expanded(
          child: GridView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 280,
              mainAxisExtent: 72 * math.max(1, textScale),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            children: [
              for (final (region, label) in _sortedRegions(provider, l10n))
                _RegionCard(
                  region: region,
                  label: label,
                  onTap: () {
                    _clearSearch();
                    setState(() {
                      _region = region;
                      _tab = 0;
                    });
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final String clearLabel;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
        color: palette.surfaceHigh,
        border: palette.frame,
        borderRadius: BorderRadius.circular(palette.corners(24)),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 20, color: palette.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              style: TextStyle(color: palette.text, fontSize: 16),
              cursorColor: palette.mark,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: palette.textMuted),
                border: InputBorder.none,
                isDense: true,
              ),
              onChanged: onChanged,
            ),
          ),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox(width: 16)
                : IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: palette.textMuted,
                    tooltip: clearLabel,
                    onPressed: onClear,
                  ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? palette.accent : palette.surfaceHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(palette.corners(20)),
            side: selected && !palette.neon
                ? BorderSide.none
                : palette.frame?.top ?? BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: palette.neon ? 14 : 18),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? palette.onAccent : palette.text,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A region in the colour its stations have in the list.
class _RegionCard extends StatelessWidget {
  const _RegionCard(
      {required this.region, required this.label, required this.onTap});

  final String region;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.of(context);
    final tile = palette.tileFor(region);
    final filled = !palette.neon && !palette.abstract;
    return Semantics(
      button: true,
      child: Material(
        color: filled ? tile : palette.surfaceHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.corners(18)),
          side: palette.neon
              ? BorderSide(color: tile, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: palette.abstract ? 10 : 16,
              vertical: 8,
            ),
            child: Row(
              children: [
                if (palette.abstract) ...[
                  AbstractArtwork(name: region, size: 44, radius: 11),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: filled
                          ? Colors.white
                          : (palette.neon ? tile : palette.text),
                      fontSize: palette.abstract ? 15 : 17,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
