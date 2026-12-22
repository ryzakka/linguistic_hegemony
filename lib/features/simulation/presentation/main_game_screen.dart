import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/audio/sound_fx.dart';
import '../../map/domain/map_event.dart';
import '../../map/domain/atlas.dart';
import '../../map/domain/landmarks.dart';
import '../../map/presentation/map_miniatures.dart';
import '../../map/presentation/world_map_controller.dart';
import '../../map/presentation/world_map_view.dart';
import '../../tech_tree/presentation/tech_tree_controller.dart';
import '../../tech_tree/presentation/tech_tree_screen.dart';
import '../domain/bases.dart';
import '../domain/country.dart';
import '../domain/game_state.dart';
import '../domain/language_family.dart';
import 'commonwealth_screen.dart';
import 'politics_screen.dart';
import '../domain/commonwealth.dart';
import 'atlas_ui.dart';
import 'atlas_art.dart';
import 'founding.dart';
import '../domain/regional_politics.dart';
import 'country_detail_sheet.dart';
import 'game_controller.dart';
import 'game_end_dialog.dart';
import 'game_setup_screen.dart';
import 'language_contest_card.dart';
import 'language_leaderboard_dialog.dart';
import 'political_council_dialog.dart';
import 'wing_drag_button.dart';
import 'guide_encyclopedia_screen.dart';
import '../../map/presentation/political_map.dart';

part 'campaign_controls.dart';

/// Penanda pusat, sayap, dan landmark untuk digambar di peta.
List<BaseMarker> _buildBaseMarkers(GameState s) {
  final playerColor = s.playerColor;
  final badge = s.writingScript.badgeGlyph;
  final byId = {for (final c in s.countries) c.id: c};
  final out = <BaseMarker>[];

  void add(
    String countryId,
    String id,
    BaseMarkerKind kind,
    Color color,
    String label, {
    bool dimmed = false,
  }) {
    final c = byId[countryId];
    if (c == null) return;
    out.add(
      BaseMarker(
        id: id,
        countryId: countryId,
        lat: c.labelCoord[0],
        lon: c.labelCoord[1],
        kind: kind,
        color: color,
        label: label,
        dimmed: dimmed,
      ),
    );
  }

  if (s.status != GameStatus.selectingOrigin && s.playerHubId != null) {
    add(
      s.playerHubId!,
      'p_hub',
      BaseMarkerKind.playerHub,
      playerColor,
      '[$badge] Pusat ${s.languageName}',
    );
  }
  for (final w in s.playerWings) {
    add(
      w.countryId,
      'p_wing_${w.countryId}',
      BaseMarkerKind.playerWing,
      playerColor,
      '[$badge] Sayap ${s.languageName}',
      dimmed: w.dormant,
    );
  }
  final rivals = s.rivals;
  if (rivals != null) {
    rivals.networks.forEach((bloc, n) {
      final name = rivals.languages[bloc]?.name ?? bloc.label;
      final color = rivalBlocColor(bloc);
      add(
        n.hubId,
        'r_hub_${bloc.name}',
        BaseMarkerKind.rivalHub,
        color,
        'Pusat $name',
        dimmed: n.hubWeakened,
      );
      for (final w in n.wings) {
        add(
          w.countryId,
          'r_wing_${bloc.name}_${w.countryId}',
          BaseMarkerKind.rivalWing,
          color,
          'Sayap $name',
        );
      }
    });
  }
  for (final w in s.macroWonders) {
    if (!w.isBuilt) continue;
    final host = landmarkHosts[w.macroRegion];
    if (host == null) continue;
    add(
      host,
      'lm_${w.macroRegion}',
      BaseMarkerKind.landmark,
      const Color(0xFFDEAD65),
      w.title,
    );
  }
  return out;
}

class MainGameScreen extends ConsumerWidget {
  const MainGameScreen({super.key});

  Future<void> _confirmOrigin(
    BuildContext context,
    GameState game,
    GameController controller,
    Country country,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Theme(
        data: atlasTheme,
        child: AlertDialog(
          insetPadding: const EdgeInsets.all(12),
          scrollable: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: brass),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AtlasBezel(
                    accent: politicalTint(game.world, country.id),
                    child: landmarks[country.id] != null
                        ? MapPiece(landmarks[country.id]!.art, size: 40)
                        : const AtlasIcon(AtlasObject.map, size: 38),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        caption('Markas utama   /   1900'),
                        const SizedBox(height: 4),
                        heading(country.name, size: 21),
                        if (landmarks[country.id] case final city?)
                          Text(
                            city.name,
                            style: const TextStyle(color: jade, fontSize: 15),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (jurisdictions1900.containsKey(country.id) ||
                    historicNames.containsKey(country.id))
                  Text(
                    jurisdictions1900[country.id] ?? historicNames[country.id]!,
                    style: const TextStyle(color: brass),
                  ),
                Text(
                  'Rumpun setempat   ·   ${country.nativeFamily.displayName}',
                ),
                const SizedBox(height: 10),
                Text(
                  [
                    if (country.neighbors.isEmpty)
                      'Tanpa tetangga darat'
                    else
                      '${country.neighbors.length} tetangga darat',
                    country.hasMajorSeaport
                        ? 'Pelabuhan besar'
                        : 'Tanpa pelabuhan besar',
                  ].join('   ·   '),
                ),
                if (game.world.of(country.id).conflict(game.currentDate.year))
                  const Text(
                    'Konflik berlangsung di wilayah ini.',
                    style: TextStyle(color: coral),
                  ),
                Text(
                  game.world.government(country.id).overview,
                  style: const TextStyle(color: brass),
                ),
                const Divider(height: 26),
                Text(
                  '${game.commonwealth?.title ?? game.languageName} akan membuka sekolah pertama di sini. Bahasa ${game.languageName} masuk kurikulum pilihan.',
                ),
                const SizedBox(height: 12),
                const Text(
                  '5 penutur fasih   •   120 pelajar   •   +4 CIP',
                  style: TextStyle(color: jade, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Kembali'),
            ),
            OrderButton(
              'Resmikan markas',
              Icons.flag,
              () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );
    if (ok == true && context.mounted) {
      controller.selectOriginCountry(country.id);
    }
  }

  Future<void> _findRegion(
    BuildContext context,
    GameState game,
    GameController controller,
  ) async {
    final map = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(worldMapControllerProvider);
    var search = '';
    final countries = game.countries.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final choice = await showDialog<Country>(
      context: context,
      builder: (ctx) => Theme(
        data: atlasTheme,
        child: Dialog(
          insetPadding: const EdgeInsets.all(12),
          child: SizedBox(
            width: 480,
            height: 510,
            child: StatefulBuilder(
              builder: (context, refresh) {
                final matches = countries.where(
                  (country) =>
                      '${country.name} ${country.id} ${landmarks[country.id]?.name ?? ''} ${atlas1900[country.id]?.freeName} ${atlas1900[country.id]?.name} ${game.world.jurisdiction(country, game.currentDate.year)} ${atlas1900[game.world.sovereign(country.id)]?.name}'
                          .toLowerCase()
                          .contains(search),
                );
                return Frame(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(
                                hintText: 'Cari kota atau wilayah',
                                prefixIcon: Icon(Icons.search),
                              ),
                              onChanged: (v) => refresh(
                                () => search = v.trim().toLowerCase(),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Tutup',
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      Expanded(
                        child: ListView(
                          key: ValueKey(search),
                          children: [
                            if (matches.isEmpty)
                              const ListTile(
                                title: Text('Wilayah tidak ditemukan'),
                              ),
                            for (final country in matches)
                              ListTile(
                                leading: landmarks[country.id] == null
                                    ? null
                                    : MapPiece(landmarks[country.id]!.art),
                                title: Text(country.name),
                                subtitle: Text(
                                  [
                                    if (landmarks[country.id] case final city?)
                                      city.name,
                                    game.world.jurisdiction(
                                      country,
                                      game.currentDate.year,
                                    ),
                                  ].join(' · '),
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.pop(context, country),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    if (choice != null && context.mounted) {
      final city = landmarks[choice.id];
      map.focus(
        choice,
        city:
            search.isNotEmpty &&
            city != null &&
            city.name.toLowerCase().contains(search),
      );
      if (game.status == GameStatus.selectingOrigin) {
        await _confirmOrigin(context, game, controller, choice);
      } else {
        controller.selectCountryForInspection(choice.id);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameControllerProvider);
    final techNodes = ref.watch(techTreeProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final choosing = gameState.status == GameStatus.selectingOrigin;
    final council = gameState.commonwealth;
    final reason = gameState.pauseReason;
    final showPause = gameState.status == GameStatus.playing &&
        gameState.activeDilemma == null && reason != null && reason != PauseReason.panel;
    final width = MediaQuery.sizeOf(context).width - MediaQuery.paddingOf(context).horizontal;
    final stacked = width < 640;
    final toolsTop = showPause && stacked ? 119.0 : 62.0;

    final unlockedIds = techNodes
        .where((t) => t.isUnlocked)
        .map((t) => t.id)
        .toSet();
    final landUnlocked = unlockedIds.contains('vec_rail_telegraph');
    final seaUnlocked = unlockedIds.contains('vec_maritime_shipping');
    final airUnlocked = unlockedIds.contains('vec_commercial_aviation');

    final step = _nextStep(gameState, landUnlocked, seaUnlocked);

    Future<void> open(_Panel panel, [Country? target]) async {
      final resume = !ref.read(gameControllerProvider).isPaused;
      controller.setPaused(true, reason: PauseReason.panel);
      final nav = Navigator.of(context);
      try {
        switch (panel) {
          case _Panel.menu:
          case _Panel.agenda:
            final choice = await _orders(context, ref, gameState, panel);
            if (choice != null && context.mounted) {
              await open(choice.panel, choice.country);
            }
          case _Panel.home:
            controller.pauseAndSave();
            nav.pushReplacement(
              MaterialPageRoute(builder: (_) => const GameSetupScreen()),
            );
          case _Panel.politics:
            await nav.push(
              MaterialPageRoute(builder: (_) => const PoliticsScreen()),
            );
          case _Panel.founders:
            await nav.push(
              MaterialPageRoute(builder: (_) => const CommonwealthScreen()),
            );
          case _Panel.research:
            await nav.push(
              MaterialPageRoute(builder: (_) => const TechTreeScreen()),
            );
          case _Panel.search:
            await _findRegion(context, gameState, controller);
          case _Panel.report:
          case _Panel.diplomacy:
            final country = target ?? gameState.selectedCountry;
            if (country == null) {
              await open(_Panel.search);
              return;
            }
            if (target != null && panel == _Panel.diplomacy) {
              controller.selectCountryForInspection(country.id);
              ref.read(worldMapControllerProvider).focus(country);
            }
            await showDialog<void>(
              context: context,
              builder: (_) => CountryDashboardDialog(
                countryId: country.id,
                operations: panel == _Panel.diplomacy,
              ),
            );
          case _Panel.key:
            final choice = await showPoliticalKey(
              context,
              gameState.world,
              countries: gameState.countries,
              year: gameState.currentDate.year,
            );
            if (choice != null && context.mounted) {
              ref.read(worldMapControllerProvider).focus(choice, city: true);
              if (!choosing) controller.selectCountryForInspection(choice.id);
            }
          case _Panel.news:
            await _showNewsList(context, [
              for (final n in gameState.newsFeed)
                ('${_date(n.timestamp)}   ·   ${n.countryName}', n.title),
            ]);
          case _Panel.routes:
            final research = await _showTransitAndEraDialog(
              context,
              gameState,
              landUnlocked: landUnlocked,
              seaUnlocked: seaUnlocked,
              airUnlocked: airUnlocked,
            );
            if (research == true && context.mounted) {
              await open(_Panel.research);
            }
          case _Panel.identity:
            await _showIdentityOverview(context, gameState);
          case _Panel.victory:
          case _Panel.ai:
            await _showGaugeInfo(context, prestige: panel == _Panel.victory);
          case _Panel.ranking:
            await showDialog<void>(
              context: context,
              builder: (_) => LanguageLeaderboardDialog(gameState: gameState),
            );
          case _Panel.council:
            await showDialog<void>(
              context: context,
              builder: (_) => const PoliticalCouncilDialog(),
            );
          case _Panel.guide:
            await GuideEncyclopediaScreen.open(context);
        }
      } finally {
        if (context.mounted &&
            resume &&
            ModalRoute.of(context)?.isCurrent == true) {
          controller.setPaused(false);
        }
      }
    }

    return CallbackShortcuts(
      bindings: {
        if (gameState.status == GameStatus.playing &&
            gameState.activeDilemma == null) ...{
          const SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
              controller.togglePause,
          const SingleActivator(LogicalKeyboardKey.keyT, includeRepeats: false): () =>
              open(_Panel.research),
          const SingleActivator(LogicalKeyboardKey.digit1, includeRepeats: false): () =>
              controller.setSpeed(1),
          const SingleActivator(LogicalKeyboardKey.digit2, includeRepeats: false): () =>
              controller.setSpeed(2),
          const SingleActivator(LogicalKeyboardKey.digit4, includeRepeats: false): () =>
              controller.setSpeed(4),
          if (council != null)
            const SingleActivator(LogicalKeyboardKey.keyP, includeRepeats: false): () =>
                open(_Panel.politics),
          if (council != null)
            const SingleActivator(LogicalKeyboardKey.keyS, includeRepeats: false): () =>
                open(_Panel.founders),
          const SingleActivator(LogicalKeyboardKey.keyA, includeRepeats: false): () =>
              open(_Panel.agenda),
          const SingleActivator(LogicalKeyboardKey.keyF, includeRepeats: false): () =>
              open(_Panel.search),
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: const Color(0xFF0C282C),
          body: SafeArea(
            child: Stack(
              children: [
                // 1. KANVAS PETA DUNIA PENUH
                Positioned.fill(
                  child: WorldMapView(
                    countries: gameState.countries,
                    world: gameState.world,
                    year: gameState.currentDate.year,
                    onSearch: choosing ? null : () => open(_Panel.search),
                    onLegend: () => open(_Panel.key),
                    onClear: () => controller.selectCountryForInspection(null),
                    onInspect: (country) => open(_Panel.report, country),
                    playerFamily: gameState.playerFamily,
                    playerColor: gameState.playerColor,
                    writingScript: gameState.writingScript,
                    phonologyStyle: gameState.phonologyStyle,
                    doctrine: gameState.doctrine,
                    landUnlocked: landUnlocked,
                    seaUnlocked: seaUnlocked,
                    airUnlocked: airUnlocked,
                    bubbles: gameState.activeBubbles,
                    baseMarkers: _buildBaseMarkers(gameState),
                    mapController: ref.read(worldMapControllerProvider),
                    arcs: gameState.activeArcs,
                    colorMode: gameState.colorMode,
                    selectedCountryId: gameState.selectedCountryId,
                    isSelectingOrigin:
                        gameState.status == GameStatus.selectingOrigin,
                    onBubbleTap: (id) {
                      final idx = gameState.activeBubbles.indexWhere(
                        (b) => b.id == id,
                      );
                      if (idx != -1) {
                        SoundFX.playBubblePop(
                          gameState.activeBubbles[idx].type,
                        );
                      }
                      controller.popBubble(id);
                      controller.saveNow();
                    },
                    onCountryTap: (country) async {
                      SoundFX.playSelectCountry();
                      if (gameState.status == GameStatus.selectingOrigin) {
                        await _confirmOrigin(
                          context,
                          gameState,
                          controller,
                          country,
                        );
                      } else {
                        if (gameState.selectedCountryId == country.id) {
                          await open(_Panel.report, country);
                        } else {
                          controller.selectCountryForInspection(country.id);
                        }
                      }
                    },
                  ),
                ),

                if (showPause)
                  Positioned.fill(
                    top: 54,
                    bottom: 60,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: brass, width: 2),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            colors: [Color(0x99632c21), Colors.transparent,
                              Colors.transparent,Color(0x99632c21)],
                            stops: [0,.12,.88,1],
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _CampaignHeader(gameState, controller, open),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _CampaignDock(gameState, open),
                ),
                if (showPause)
                  Positioned(
                    top: 54,
                    left: stacked || width >= 1060 ? 8 : 62,
                    right: stacked || width >= 1060 ? 8 : width < 820 ? 286 : 336,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: _PauseRibbon(reason, gameState.gameSpeed, controller.togglePause),
                    ),
                  ),
                if (!choosing) ...[
                  Positioned(
                    top: toolsTop,
                    right: 9,
                    child: _Briefing(gameState, step, open),
                  ),
                  Positioned(left: 8, top: toolsTop, child: const WingDragButton()),
                ],

                // 6. MODAL DILEMA KEBIJAKAN / EVENT REGIONAL
                if (gameState.activeDilemma != null)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black54,
                      child: Center(
                        child: _CleanDilemmaDialog(
                          key: ValueKey(gameState.activeDilemma!.id),
                          dilemma: gameState.activeDilemma!,
                          currentCIP: gameState.culturalPoints,

                          onSelect: (opt) => controller.resolveDilemma(opt),
                        ),
                      ),
                    ),
                  ),

                // 7. DIALOG MENANG / KALAH
                if (gameState.status == GameStatus.victory ||
                    gameState.status == GameStatus.defeat)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black54,
                      child: Center(
                        child: GameEndDialog(
                          state: gameState,
                          onRestart: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const GameSetupScreen(),
                              ),
                            );
                          },
                        ),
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

// ─────────────────────────────────────────────────────────────────────────────
//  KARTU PELACAK MANDAT ERA & DIALOG STATUS JARINGAN
// ─────────────────────────────────────────────────────────────────────────────

Future<bool?> _showTransitAndEraDialog(
  BuildContext context,
  GameState s, {
  required bool landUnlocked,
  required bool seaUnlocked,
  required bool airUnlocked,
}) {
  final phase = s.globalizationPhase;
  final mandate = s.currentEraMandate;

  return showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF09191C),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: rim, width: 1.5),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: phase.badgeColor.withValues(alpha: 0.20),
                        shape: BoxShape.circle,
                        border: Border.all(color: phase.badgeColor, width: 1.8),
                      ),
                      child: Icon(
                        Icons.history_edu_rounded,
                        size: 20,
                        color: phase.badgeColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            phase.title,
                            style: const TextStyle(
                              fontFamily: "Cinzel",
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: ivory,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tahun Berjalan: ${s.currentDate.year} • Traktat Resmi: ${s.treatyCountriesCount} Negara',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color.lerp(
                                phase.badgeColor,
                                Colors.white,
                                0.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(ctx).pop(),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFFB9CDC6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  phase.summary,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: Color(0xFFD3DED1),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: phase.badgeColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            mandate.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFE6BD78),
                            ),
                          ),
                          Text(
                            mandate.isCompleted
                                ? 'SELESAI'
                                : 'Hadiah: ${mandate.rewardText}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF86EFAC),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mandate.objectiveText,
                        style: const TextStyle(fontSize: 13, color: ivory),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'GERBANG TRANSIT & PERTUKARAN (TAB JARINGAN & MEDIA)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    color: Color(0xFFB9CDC6),
                  ),
                ),
                const SizedBox(height: 6),
                _GateStatusRow(
                  icon: Icons.train_rounded,
                  title: 'Stasiun & Koridor Kereta Darat',
                  req:
                      'Riset   ·   Traktat Kereta Lintas Batas & Kantor Berita',
                  unlocked: landUnlocked,
                  color: const Color(0xFFDEAD65),
                ),
                const SizedBox(height: 6),
                _GateStatusRow(
                  icon: Icons.directions_boat_rounded,
                  title: 'Pelabuhan & Armada Niaga Laut',
                  req: 'Riset   ·   Konsorsium Pelabuhan & Armada Niaga',
                  unlocked: seaUnlocked,
                  color: const Color(0xFF26A69A),
                ),
                const SizedBox(height: 6),
                _GateStatusRow(
                  icon: Icons.flight_rounded,
                  title: 'Bandara & Penerbangan Internasional',
                  req: 'Riset   ·   Perjanjian Koridor Bandara & Penerbangan',
                  unlocked: airUnlocked,
                  color: const Color(0xFF82C9CA),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDEAD65),
                    foregroundColor: const Color(0xFF422006),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop(true);
                  },
                  icon: const Icon(Icons.account_tree_rounded, size: 16),
                  label: const Text(
                    'Buka pohon teknologi',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _GateStatusRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String req;
  final bool unlocked;
  final Color color;

  const _GateStatusRow({
    required this.icon,
    required this.title,
    required this.req,
    required this.unlocked,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: unlocked
            ? color.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: unlocked
              ? color.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: unlocked ? color : const Color(0xFF90A69F),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: ivory,
                  ),
                ),
                Text(
                  req,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFB9CDC6),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
            decoration: BoxDecoration(
              color: unlocked ? color : const Color(0xFF334155),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              unlocked ? 'TERBUKA' : 'TERKUNCI',
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w900,
                color: ivory,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LENCANA IDENTITAS & GALERI JEJAK PERADABAN BAHASA PEMAIN
// ─────────────────────────────────────────────────────────────────────────────

Future<void> _showIdentityOverview(BuildContext context, GameState s) {
  final c = s.playerColor;
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 480),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF09191C),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: rim, width: 1.5),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: ivory, width: 2),
                      ),
                      child: Text(
                        s.writingScript.badgeGlyph,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: ivory,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.languageName.toUpperCase(),
                            style: const TextStyle(
                              fontFamily: "Cinzel",
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: ivory,
                            ),
                          ),
                          Text(
                            '${s.playerFamily.displayName} • Mode ${s.difficulty}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color.lerp(c, Colors.white, 0.35),
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(ctx).pop(),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFFB9CDC6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _TraitRow(
                  icon: s.doctrine.icon,
                  title: 'Doktrin: ${s.doctrine.title}',
                  desc: s.doctrine.subtitle,
                  color: c,
                ),
                const SizedBox(height: 6),
                _TraitRow(
                  icon: Icons.edit_rounded,
                  title:
                      'Aksara: ${s.writingScript.title} [${s.writingScript.badgeGlyph}]',
                  desc: s.writingScript.effectText,
                  color: c,
                ),
                const SizedBox(height: 6),
                _TraitRow(
                  icon: Icons.graphic_eq_rounded,
                  title:
                      'Fonologi: ${s.phonologyStyle.title} [${s.phonologyStyle.waveBadge}]',
                  desc: s.phonologyStyle.effectText,
                  color: c,
                ),
                if (s.culturalArtifacts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'JEJAK PERADABAN & TONGGAK TRAKTAT DUNIA',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      color: Color(0xFFE6BD78),
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final art in s.culturalArtifacts.take(6))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_stories_rounded,
                            size: 13,
                            color: Color(0xFFE6BD78),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              art,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ivory,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _TraitRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;

  const _TraitRow({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: ivory,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 9.8,
                    height: 1.28,
                    color: Color(0xFFD3DED1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  KOMPONEN HUD
// ─────────────────────────────────────────────────────────────────────────────

class _LayerMenu extends StatelessWidget {
  final MapColorMode mode;
  final Color accentColor;
  final ValueChanged<MapColorMode> onSelected;
  const _LayerMenu({
    required this.mode,
    required this.accentColor,
    required this.onSelected,
  });

  static const List<(MapColorMode, String, IconData)> _items = [
    (MapColorMode.political, 'Negara', Icons.flag_rounded),
    (MapColorMode.hegemony, 'Sebaran', Icons.public_rounded),
    (MapColorMode.languageFamily, 'Rumpun', Icons.account_tree_rounded),
    (MapColorMode.regionalBloc, 'Blok', Icons.grid_view_rounded),
    (MapColorMode.resistance, 'Purisme', Icons.shield_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final cur = _items.firstWhere(
      (e) => e.$1 == mode,
      orElse: () => _items.first,
    );
    final lightAccent = mode == MapColorMode.political
        ? brass
        : Color.lerp(accentColor, ivory, 0.42)!;
    return PopupMenuButton<MapColorMode>(
      tooltip: 'Mode peta',
      onSelected: onSelected,
      color: const Color(0xFF163637),
      offset: const Offset(0, 38),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
        side: BorderSide(color: rim.withValues(alpha: 0.8)),
      ),
      itemBuilder: (_) => [
        for (final it in _items)
          PopupMenuItem<MapColorMode>(
            value: it.$1,
            height: 36,
            child: Row(
              children: [
                Icon(
                  it.$3,
                  size: 16,
                  color: it.$1 == mode ? lightAccent : const Color(0xFFB9CDC6),
                ),
                const SizedBox(width: 8),
                Text(
                  it.$2,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: it.$1 == mode
                        ? Colors.white
                        : const Color(0xFFD3DED1),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 8, right: 4),
        decoration: BoxDecoration(
          color: pine,
          border: Border.all(color: rim),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mode == MapColorMode.political)
              const AtlasIcon(AtlasObject.globe, size: 23)
            else
              Icon(cur.$3, size: 17, color: lightAccent),
            const SizedBox(width: 5),
            Text(
              cur.$2,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: ivory,
              ),
            ),
            const Icon(
              Icons.arrow_drop_down_rounded,
              size: 18,
              color: Color(0xFFB9CDC6),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  final IconData icon;
  final String label;
  final String pct;
  final double value;
  final Color from;
  final Color to;

  const _StatBar({
    required this.icon,
    required this.label,
    required this.pct,
    required this.value,
    required this.from,
    required this.to,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: from),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFD3DED1),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              pct,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: from,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: rim.withValues(alpha: 0.8)),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: value.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: v,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [from, to]),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> _showGaugeInfo(BuildContext context, {required bool prestige}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _GaugeInfoDialog(prestige: prestige),
  );
}

class _GaugeInfoDialog extends ConsumerWidget {
  final bool prestige;
  const _GaugeInfoDialog({required this.prestige});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(gameControllerProvider);
    final hegemony = s.globalHegemonyProgress;
    final ai = s.aiTranslationProgress;

    final String title;
    final String subtitle;
    final IconData icon;
    final Color accent;
    final double ringValue;
    final List<Widget> rows;

    if (prestige) {
      title = 'Pengaruh dunia';
      subtitle =
          'Ambisi budaya tercapai bila 65% penduduk dunia fasih, atau 40% dengan 4 pusat adidaya yang masing-masing mencapai 45%.';
      icon = Icons.language_rounded;
      accent = s.playerColor;
      ringValue = (hegemony / 0.65).clamp(0.0, 1.0);
      rows = [
        _StatBar(
          icon: Icons.public_rounded,
          label: 'Fasih dan penutur ibu',
          pct: '${(hegemony * 100).toStringAsFixed(1)}%',
          value: (hegemony / 0.65).clamp(0.0, 1.0),
          from: Color.lerp(s.playerColor, Colors.white, 0.25)!,
          to: s.playerColor,
        ),
        const SizedBox(height: 8),
        _InfoLine(
          icon: Icons.flag_outlined,
          label: 'Pusat adidaya',
          value: '${s.capturedSuperpowersCount} / 4',
        ),
        _InfoLine(
          icon: Icons.movie_filter_rounded,
          label: 'Daya Tarik Budaya',
          value: s.globalVirality.toStringAsFixed(0),
        ),
        _InfoLine(
          icon: Icons.science_rounded,
          label: 'Wibawa Akademik',
          value: s.globalPrestige.toStringAsFixed(0),
        ),
        _InfoLine(
          icon: Icons.anchor_rounded,
          label: 'Utilitas Niaga',
          value: s.globalCommercial.toStringAsFixed(0),
        ),
        _InfoLine(
          icon: Icons.school_rounded,
          label: 'Kapasitas Pedagogis',
          value: s.globalPedagogy.toStringAsFixed(0),
        ),
        _InfoLine(
          icon: Icons.gavel_rounded,
          label: 'Pengaruh Diplomasi',
          value: s.globalDominance.toStringAsFixed(0),
        ),
        _InfoLine(
          icon: Icons.verified_user_rounded,
          label: 'Negara Bertraktat / Ko-Resmi',
          value: '${s.treatyCountriesCount} / ${s.coOfficialCountriesCount}',
        ),
      ];
    } else {
      title = 'Gesekan & Riset AI';
      subtitle = s.currentDate.year < 1985
          ? 'Riset AI Translator baru dimulai saat memasuki Era Globalisasi Akhir (1985+).'
          : 'Pada 100%, pengaruh budaya berkurang 2 poin per tahun. Kampanye tetap berlanjut.';
      icon = Icons.smart_toy_rounded;
      accent = ai >= 0.75 ? const Color(0xFFFA8A71) : const Color(0xFFE6BD78);
      ringValue = ai.clamp(0.0, 1.0);
      final status = s.currentDate.year < 1985
          ? 'Pra-Komputasi'
          : (ai >= 0.9
                ? 'GAWAT'
                : (ai >= 0.75
                      ? 'Waspada'
                      : (ai >= 0.5 ? 'Meningkat' : 'Aman')));
      rows = [
        _StatBar(
          icon: Icons.smart_toy_rounded,
          label: 'Riset AI penerjemah',
          pct: '${(ai * 100).toStringAsFixed(0)}%',
          value: ai.clamp(0.0, 1.0),
          from: const Color(0xFFFCA5A5),
          to: const Color(0xFFDC2626),
        ),
        const SizedBox(height: 10),
        _InfoLine(
          icon: Icons.local_fire_department_rounded,
          label: 'Gesekan Geopolitik',
          value: '${(s.globalThreat * 100).toStringAsFixed(0)}%',
        ),
        _InfoLine(
          icon: Icons.call_split_rounded,
          label: 'Risiko Fragmentasi Dialek',
          value: s.globalDriftRisk.toStringAsFixed(0),
        ),
        _InfoLine(
          icon: Icons.shield_moon_rounded,
          label: 'Status',
          value: status,
        ),
      ];
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF09191C),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: accent.withValues(alpha: 0.5)),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    SizedBox.square(
                      dimension: 48,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: ringValue,
                              color: accent,
                              backgroundColor: pine,
                            ),
                          ),
                          Icon(icon, color: accent),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: "Cinzel",
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: ivory,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFFB9CDC6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(5),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFFB9CDC6),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...rows,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Icon(icon, size: 14, color: const Color(0xFFB9CDC6)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFFD3DED1)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: ivory,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BERITA BERJALAN
// ─────────────────────────────────────────────────────────────────────────────

Future<void> _showNewsList(BuildContext context, List<(String, String)> items) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 560),
        child: Frame(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const AtlasIcon(AtlasObject.newspaper),
                  const SizedBox(width: 10),
                  Expanded(child: heading('Kabar dunia', size: 20)),
                  IconButton(
                    tooltip: 'Tutup',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(color: rim),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (items.isEmpty) const Text('Belum ada kabar.'),
                    for (final (source, news) in items)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            caption(source),
                            const SizedBox(height: 4),
                            Text(news, style: const TextStyle(fontSize: 16)),
                          ],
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
  );
}

class _CleanDilemmaDialog extends StatelessWidget {
  final DilemmaEvent dilemma;
  final int currentCIP;
  final ValueChanged<DilemmaOption> onSelect;
  const _CleanDilemmaDialog({
    super.key,
    required this.dilemma,
    required this.currentCIP,
    required this.onSelect,
  });
  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 520;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 650, maxWidth: 660),
        child: Frame(
          padding: const EdgeInsets.all(12),
          child: ListView(
            shrinkWrap: true,
            children: [
              if (!small)
                Engraving(dilemma.macroRegion == null ? 2 : 3, height: 115),
              const SizedBox(height: 8),
              caption('Jeda otomatis • Pilih keputusan', color: coral),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: caption(dilemma.macroRegion ?? 'Keputusan global'),
                  ),
                  caption('$currentCIP CIP'),
                ],
              ),
              const SizedBox(height: 8),
              heading(dilemma.title, size: small ? 18 : 23),
              const SizedBox(height: 8),
              Text(
                dilemma.description,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.35,
                  color: muted,
                ),
              ),
              const SizedBox(height: 14),
              for (final (i, o) in dilemma.options.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _option(i, o),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(int i, DilemmaOption o) {
    final ok = currentCIP >= o.cipCost;
    final accent = o.triggeredCrisisId != null
        ? coral
        : o.isTraitOption
        ? jade
        : brass;
    return Frame(
      padding: const EdgeInsets.all(12),
      onTap: ok ? () => onSelect(o) : null,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: ok ? accent : muted,
            radius: 16,
            child: ok
                ? Text(String.fromCharCode(65 + i), style: display(17, night))
                : const Icon(Icons.lock_outline, size: 17, color: night),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (o.traitBadge != null) caption(o.traitBadge!, color: jade),
                Text(
                  o.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ok ? ivory : muted,
                  ),
                ),
                Text(
                  o.effectSummary,
                  style: TextStyle(color: accent, fontSize: 15),
                ),
                if (!ok)
                  Text(
                    'Kurang ${o.cipCost - currentCIP} CIP',
                    style: const TextStyle(color: coral),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ok) const ActionMark(label: 'Pilih'),
              Text(
                o.cipCost == 0 ? 'Gratis' : '${o.cipCost} CIP',
                style: TextStyle(
                  color: ok ? brass : coral,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
