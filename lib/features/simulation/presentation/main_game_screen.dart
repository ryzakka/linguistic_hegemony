import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/audio/sound_fx.dart';
import '../../map/domain/map_event.dart';
import '../../map/presentation/world_map_controller.dart';
import '../../map/presentation/world_map_view.dart';
import '../../tech_tree/presentation/tech_tree_controller.dart';
import '../../tech_tree/presentation/tech_tree_screen.dart';
import '../domain/bases.dart';
import '../domain/country.dart';
import '../domain/game_state.dart';
import '../domain/language_family.dart';
import 'country_detail_sheet.dart';
import 'game_controller.dart';
import 'game_end_dialog.dart';
import 'game_setup_screen.dart';
import 'language_contest_card.dart';
import 'language_leaderboard_dialog.dart';
import 'political_council_dialog.dart';
import 'wing_drag_button.dart';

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
    out.add(BaseMarker(
      id: id,
      countryId: countryId,
      lat: c.labelCoord[0],
      lon: c.labelCoord[1],
      kind: kind,
      color: color,
      label: label,
      dimmed: dimmed,
    ));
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
      const Color(0xFFF59E0B),
      w.title,
    );
  }
  return out;
}

class MainGameScreen extends ConsumerWidget {
  const MainGameScreen({super.key});

  void _openCountryDashboard(BuildContext context, Country country) {
    showDialog(
      context: context,
      builder: (_) => CountryDashboardDialog(countryId: country.id),
    );
  }

  Future<void> _openTechTree(
      BuildContext context,
      GameState gameState,
      GameController controller,
      ) async {
    final wasRunning = !gameState.isPaused;
    if (wasRunning) controller.setPaused(true);
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TechTreeScreen()),
    );
    if (wasRunning) controller.setPaused(false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameControllerProvider);
    final techNodes = ref.watch(techTreeProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final dateFormat = DateFormat('MMM yyyy');

    final unlockedIds =
    techNodes.where((t) => t.isUnlocked).map((t) => t.id).toSet();
    final landUnlocked = unlockedIds.contains('vec_rail_telegraph');
    final seaUnlocked = unlockedIds.contains('vec_maritime_shipping');
    final airUnlocked = unlockedIds.contains('vec_commercial_aviation');

    final selectedCountry = gameState.selectedCountry;
    final prestigeRatio =
    (gameState.globalHegemonyProgress / 0.65).clamp(0.0, 1.0);
    final prestigeHigh = prestigeRatio >= 0.75;
    final aiProgress = gameState.aiTranslationProgress.clamp(0.0, 1.0);
    final phase = gameState.globalizationPhase;
    final mandate = gameState.currentEraMandate;

    return Scaffold(
      backgroundColor: const Color(0xFF0B2538),
      body: SafeArea(
        child: Stack(
          children: [
            // 1. KANVAS PETA DUNIA PENUH
            Positioned.fill(
              child: WorldMapView(
                countries: gameState.countries,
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
                  final idx =
                  gameState.activeBubbles.indexWhere((b) => b.id == id);
                  if (idx != -1) {
                    SoundFX.playBubblePop(gameState.activeBubbles[idx].type);
                  }
                  controller.popBubble(id);
                },
                onCountryTap: (country) async {
                  SoundFX.playSelectCountry();
                  if (gameState.status == GameStatus.selectingOrigin) {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Tetapkan Markas Utama?'),
                        content: Text(
                          'Markas utama konsorsium ${gameState.languageName} '
                              '(${gameState.identityBadge}) akan didirikan di '
                              '${country.name} pada tahun ${gameState.currentDate.year} '
                              'dengan status awal Kurikulum Sekolah Pilihan.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('BATAL'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('RESMIKAN MARKAS'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) controller.selectOriginCountry(country.id);
                  } else {
                    controller.selectCountryForInspection(country.id);
                  }
                },
              ),
            ),

            // 2. TOOLBAR KIRI ATAS
            Positioned(
              top: 6,
              left: 8,
              child: _GlassPanel(
                padding: const EdgeInsets.all(3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HudIcon(
                      icon: Icons.home_rounded,
                      tooltip: 'Menu utama',
                      onTap: () {
                        controller.pauseAndSave();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const GameSetupScreen(),
                          ),
                        );
                      },
                    ),
                    _IdentityBadge(
                      state: gameState,
                      onTap: () => _showIdentityOverview(context, gameState),
                    ),
                    _TransitGatesMini(
                      landUnlocked: landUnlocked,
                      seaUnlocked: seaUnlocked,
                      airUnlocked: airUnlocked,
                      onTap: () => _showTransitAndEraDialog(
                        context,
                        gameState,
                        landUnlocked: landUnlocked,
                        seaUnlocked: seaUnlocked,
                        airUnlocked: airUnlocked,
                        onOpenTechTree: () =>
                            _openTechTree(context, gameState, controller),
                      ),
                    ),
                    _HudIcon(
                      icon: Icons.emoji_events_rounded,
                      tooltip: 'Peringkat',
                      tint: const Color(0xFFFBBF24),
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) =>
                            LanguageLeaderboardDialog(gameState: gameState),
                      ),
                    ),
                    _HudIcon(
                      icon: gameState.isCouncilUnlocked
                          ? Icons.account_balance_rounded
                          : Icons.lock_outline_rounded,
                      tooltip: gameState.activeResolution != null
                          ? 'Sidang ${gameState.activeResolution!.daysUntilVote} tick'
                          : 'Dewan politik',
                      tint: gameState.activeResolution != null
                          ? const Color(0xFFF87171)
                          : (gameState.isCouncilUnlocked
                          ? const Color(0xFFE2E8F0)
                          : const Color(0xFF64748B)),
                      active: gameState.activeResolution != null,
                      onTap: () {
                        if (!gameState.isCouncilUnlocked) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Kursi Dewan Politik terbuka saat memasuki Era Maritim (1945) atau mencapai 12% paparan dunia!',
                              ),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                        showDialog(
                          context: context,
                          builder: (_) => const PoliticalCouncilDialog(),
                        );
                      },
                    ),
                    _HudIcon(
                      icon: Icons.auto_awesome_rounded,
                      tooltip: gameState.autoCollectYellow
                          ? 'Otomatis selesaikan Misi Atase/Niaga: HIDUP'
                          : 'Otomatis selesaikan Misi Atase/Niaga: MATI',
                      tint: gameState.autoCollectYellow
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFF64748B),
                      active: gameState.autoCollectYellow,
                      onTap: controller.toggleAutoCollectYellow,
                    ),
                    const _HudDivider(),
                    _LayerMenu(
                      mode: gameState.colorMode,
                      accentColor: gameState.playerColor,
                      onSelected: controller.setMapColorMode,
                    ),
                  ],
                ),
              ),
            ),

            // 3. KANAN ATAS: Krisis, Era, Tanggal & Kecepatan
            Positioned(
              top: 6,
              right: 8,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (gameState.activeCrisesCount > 0) ...[
                    _CrisisBadge(
                      count: gameState.activeCrisesCount,
                      onTap: () {
                        final crisisCountry = gameState.countries.firstWhere(
                              (c) => c.hasCrisis,
                        );
                        controller.selectCountryForInspection(crisisCountry.id);
                        _openCountryDashboard(context, crisisCountry);
                      },
                    ),
                    const SizedBox(width: 6),
                  ],
                  _GlassPanel(
                    padding: const EdgeInsets.fromLTRB(6, 3, 3, 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _EraPhaseChip(
                          phase: phase,
                          onTap: () => _showTransitAndEraDialog(
                            context,
                            gameState,
                            landUnlocked: landUnlocked,
                            seaUnlocked: seaUnlocked,
                            airUnlocked: airUnlocked,
                            onOpenTechTree: () =>
                                _openTechTree(context, gameState, controller),
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 11,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          dateFormat.format(gameState.currentDate).toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 10.5,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _SpeedBtn(
                          icon: Icons.pause_rounded,
                          active: gameState.isPaused,
                          accent: gameState.playerColor,
                          onTap: () => controller.togglePause(),
                        ),
                        _SpeedBtn(
                          icon: Icons.play_arrow_rounded,
                          active:
                          !gameState.isPaused && gameState.gameSpeed == 1,
                          accent: gameState.playerColor,
                          onTap: () => controller.setSpeed(1),
                        ),
                        _SpeedBtn(
                          icon: Icons.fast_forward_rounded,
                          badge: !gameState.isPaused && gameState.gameSpeed >= 2
                              ? '${gameState.gameSpeed}x'
                              : null,
                          active:
                          !gameState.isPaused && gameState.gameSpeed >= 2,
                          accent: gameState.playerColor,
                          onTap: () => controller.setSpeed(
                            gameState.gameSpeed == 2 ? 4 : 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 3b. TOMBOL SAYAP
            if (gameState.status == GameStatus.playing)
              const Positioned(
                left: 8,
                top: 50,
                child: WingDragButton(),
              ),

            // 3c. KARTU TARGET MANDAT ERA (Mengarahkan fokus pemain)
            if (gameState.status == GameStatus.playing)
              Positioned(
                top: 48,
                right: 8,
                child: _EraMandateBanner(
                  mandate: mandate,
                  accentColor: phase.badgeColor,
                  onTap: () => _showTransitAndEraDialog(
                    context,
                    gameState,
                    landUnlocked: landUnlocked,
                    seaUnlocked: seaUnlocked,
                    airUnlocked: airUnlocked,
                    onOpenTechTree: () =>
                        _openTechTree(context, gameState, controller),
                  ),
                ),
              ),

            // 4. TENGAH ATAS: Ajakan awal memilih markas utama
            if (gameState.status == GameStatus.selectingOrigin)
              Positioned(
                top: 50,
                left: 64,
                right: 64,
                child: Center(
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: gameState.playerColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Colors.black38, blurRadius: 10),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.touch_app_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Tahun 1900 • Ketuk negara untuk mendirikan Markas Utama ${gameState.languageName} [${gameState.identityBadge}]',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // 5. PANEL BAWAH
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.88),
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black38,
                      blurRadius: 12,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _CipChip(
                      points: gameState.culturalPoints,
                      onTap: () =>
                          _openTechTree(context, gameState, controller),
                    ),
                    const SizedBox(width: 8),
                    _CountryChip(
                      name: selectedCountry?.name ?? 'Pilih wilayah',
                      statusBadge: selectedCountry?.officialStatus.shortBadge,
                      accentColor: gameState.playerColor,
                      onTap: () {
                        if (selectedCountry == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                              Text('Ketuk sebuah negara di peta dahulu.'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                        _openCountryDashboard(context, selectedCountry);
                      },
                    ),
                    const SizedBox(width: 12),
                    _RingGauge(
                      value: prestigeRatio,
                      color: prestigeHigh
                          ? const Color(0xFFFBBF24)
                          : gameState.playerColor,
                      icon: Icons.language_rounded,
                      mode: prestigeHigh ? _GaugeMode.glow : _GaugeMode.calm,
                      onTap: () => _showGaugeInfo(context, prestige: true),
                    ),
                    const SizedBox(width: 8),
                    _RingGauge(
                      value: aiProgress,
                      color: aiProgress >= 0.75
                          ? const Color(0xFFEF4444)
                          : (aiProgress >= 0.5
                          ? const Color(0xFFF97316)
                          : const Color(0xFFFBBF24)),
                      icon: Icons.smart_toy_rounded,
                      mode: aiProgress >= 0.9
                          ? _GaugeMode.critical
                          : (aiProgress >= 0.75
                          ? _GaugeMode.warning
                          : _GaugeMode.calm),
                      onTap: () => _showGaugeInfo(context, prestige: false),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NewsTicker(
                        items: [
                          for (final n in gameState.newsFeed.take(12))
                            (n.countryName, n.title),
                        ],
                        onTap: () => _showNewsList(context, [
                          for (final n in gameState.newsFeed.take(12))
                            (n.countryName, n.title),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),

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
                      playerColor: gameState.playerColor,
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
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  KARTU PELACAK MANDAT ERA & DIALOG STATUS JARINGAN
// ─────────────────────────────────────────────────────────────────────────────

class _EraMandateBanner extends StatelessWidget {
  final EraMandateStatus mandate;
  final Color accentColor;
  final VoidCallback onTap;

  const _EraMandateBanner({
    required this.mandate,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final done = mandate.isCompleted;
    final barColor = done ? const Color(0xFF22C55E) : accentColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 245,
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 7),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A).withValues(alpha: 0.84),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: barColor.withValues(alpha: 0.55),
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  done ? Icons.verified_rounded : Icons.flag_circle_rounded,
                  size: 13,
                  color: barColor,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    mandate.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 8.8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                      color: Color.lerp(barColor, Colors.white, 0.35),
                    ),
                  ),
                ),
                Text(
                  done
                      ? 'TUNTAS'
                      : '${(mandate.progress * 100).round()}%',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: barColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              done
                  ? 'Hadiah diterima (${mandate.rewardText})'
                  : mandate.objectiveText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: mandate.progress.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EraPhaseChip extends StatelessWidget {
  final GlobalizationPhase phase;
  final VoidCallback onTap;

  const _EraPhaseChip({required this.phase, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = phase.badgeColor;
    return Tooltip(
      message: '${phase.title}\nKetuk untuk melihat Mandat Era & Jaringan Transit',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: c.withValues(alpha: 0.65)),
          ),
          child: Text(
            phase.shortLabel,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              color: Color.lerp(c, Colors.white, 0.35),
            ),
          ),
        ),
      ),
    );
  }
}

class _TransitGatesMini extends StatelessWidget {
  final bool landUnlocked;
  final bool seaUnlocked;
  final bool airUnlocked;
  final VoidCallback onTap;

  const _TransitGatesMini({
    required this.landUnlocked,
    required this.seaUnlocked,
    required this.airUnlocked,
    required this.onTap,
  });

  Widget _dot(IconData icon, bool unlocked, Color activeColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Icon(
        icon,
        size: 13,
        color: unlocked ? activeColor : const Color(0xFF64748B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Status Jaringan Transit (Stasiun • Pelabuhan • Bandara)',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 30,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dot(Icons.train_rounded, landUnlocked, const Color(0xFFF59E0B)),
              _dot(
                Icons.directions_boat_rounded,
                seaUnlocked,
                const Color(0xFF26A69A),
              ),
              _dot(Icons.flight_rounded, airUnlocked, const Color(0xFF38BDF8)),
            ],
          ),
        ),
      ),
    );
  }
}

void _showTransitAndEraDialog(
    BuildContext context,
    GameState s, {
      required bool landUnlocked,
      required bool seaUnlocked,
      required bool airUnlocked,
      required VoidCallback onOpenTechTree,
    }) {
  final phase = s.globalizationPhase;
  final mandate = s.currentEraMandate;

  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: phase.badgeColor.withValues(alpha: 0.65),
              width: 1.5,
            ),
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
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tahun Berjalan: ${s.currentDate.year} • Traktat Resmi: ${s.treatyCountriesCount} Negara',
                            style: TextStyle(
                              fontSize: 10.5,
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
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  phase.summary,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.35,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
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
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFBBF24),
                            ),
                          ),
                          Text(
                            mandate.isCompleted
                                ? 'SELESAI'
                                : 'Hadiah: ${mandate.rewardText}',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF86EFAC),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mandate.objectiveText,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'GERBANG TRANSIT & PERTUKARAN (TAB JARINGAN & MEDIA)',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 6),
                _GateStatusRow(
                  icon: Icons.train_rounded,
                  title: 'Stasiun & Koridor Kereta Darat',
                  req: 'Simpul: Traktat Kereta Lintas Batas & Kantor Berita (8 CIP)',
                  unlocked: landUnlocked,
                  color: const Color(0xFFF59E0B),
                ),
                const SizedBox(height: 6),
                _GateStatusRow(
                  icon: Icons.directions_boat_rounded,
                  title: 'Pelabuhan & Armada Niaga Laut',
                  req: 'Simpul: Konsorsium Pelabuhan & Armada Niaga (13 CIP)',
                  unlocked: seaUnlocked,
                  color: const Color(0xFF26A69A),
                ),
                const SizedBox(height: 6),
                _GateStatusRow(
                  icon: Icons.flight_rounded,
                  title: 'Bandara & Penerbangan Internasional',
                  req: 'Simpul: Perjanjian Koridor Bandara & Penerbangan (22 CIP)',
                  unlocked: airUnlocked,
                  color: const Color(0xFF38BDF8),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: const Color(0xFF422006),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onOpenTechTree();
                  },
                  icon: const Icon(Icons.account_tree_rounded, size: 16),
                  label: const Text(
                    'Buka Pohon Kebijakan & Lembaga (CIP)',
                    style:
                    TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900),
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
        borderRadius: BorderRadius.circular(11),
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
            color: unlocked ? color : const Color(0xFF64748B),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  req,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF94A3B8),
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
                color: Colors.white,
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

class _IdentityBadge extends StatelessWidget {
  final GameState state;
  final VoidCallback onTap;

  const _IdentityBadge({required this.state, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = state.playerColor;
    return Tooltip(
      message:
      'Profil & Jejak Peradaban ${state.languageName} (${state.identityBadge})',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 30,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.withValues(alpha: 0.65), width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(state.doctrine.icon, size: 13, color: c),
              const SizedBox(width: 4),
              Text(
                state.identityBadge,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showIdentityOverview(BuildContext context, GameState s) {
  final c = s.playerColor;
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 480),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.withValues(alpha: 0.65), width: 1.5),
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
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        s.writingScript.badgeGlyph,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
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
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${s.playerFamily.displayName} • Mode ${s.difficulty}',
                            style: TextStyle(
                              fontSize: 10.5,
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
                        color: Color(0xFF94A3B8),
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
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      color: Color(0xFFFBBF24),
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
                            color: Color(0xFFFBBF24),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              art,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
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
        borderRadius: BorderRadius.circular(11),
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
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 9.8,
                    height: 1.28,
                    color: Color(0xFFCBD5E1),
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

class _GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const _GlassPanel({required this.child, required this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withValues(alpha: 0.80),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: child,
    );
  }
}

class _HudDivider extends StatelessWidget {
  const _HudDivider();

  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 20,
    margin: const EdgeInsets.symmetric(horizontal: 5),
    color: Colors.white.withValues(alpha: 0.14),
  );
}

class _HudIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color? tint;
  final bool active;
  final VoidCallback onTap;

  const _HudIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.tint,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = tint ?? const Color(0xFFE2E8F0);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: active ? c.withValues(alpha: 0.20) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: c),
        ),
      ),
    );
  }
}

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
    (MapColorMode.hegemony, 'Sebaran', Icons.public_rounded),
    (MapColorMode.languageFamily, 'Rumpun', Icons.account_tree_rounded),
    (MapColorMode.regionalBloc, 'Blok', Icons.grid_view_rounded),
    (MapColorMode.resistance, 'Purisme', Icons.shield_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final cur =
    _items.firstWhere((e) => e.$1 == mode, orElse: () => _items.first);
    final lightAccent = Color.lerp(accentColor, Colors.white, 0.25)!;
    return PopupMenuButton<MapColorMode>(
      tooltip: 'Mode peta',
      onSelected: onSelected,
      color: const Color(0xFF1E293B),
      offset: const Offset(0, 38),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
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
                  color: it.$1 == mode ? lightAccent : const Color(0xFF94A3B8),
                ),
                const SizedBox(width: 8),
                Text(
                  it.$2,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color:
                    it.$1 == mode ? Colors.white : const Color(0xFFCBD5E1),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        height: 32,
        padding: const EdgeInsets.only(left: 8, right: 4),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(cur.$3, size: 14, color: lightAccent),
            const SizedBox(width: 5),
            Text(
              cur.$2,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const Icon(
              Icons.arrow_drop_down_rounded,
              size: 18,
              color: Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeedBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final Color accent;
  final String? badge;
  final VoidCallback onTap;

  const _SpeedBtn({
    required this.icon,
    required this.active,
    required this.accent,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(left: 2),
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: active ? accent : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: active ? Colors.white : const Color(0xFFCBD5E1),
            ),
            if (badge != null)
              Positioned(
                right: 2,
                bottom: 1,
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CrisisBadge extends StatefulWidget {
  final int count;
  final VoidCallback onTap;
  const _CrisisBadge({required this.count, required this.onTap});

  @override
  State<_CrisisBadge> createState() => _CrisisBadgeState();
}

class _CrisisBadgeState extends State<_CrisisBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEF4444)
                    .withValues(alpha: 0.35 + 0.3 * _c.value),
                blurRadius: 6 + 8 * _c.value,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: Colors.white,
              ),
              const SizedBox(width: 5),
              Text(
                '${widget.count} Krisis',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CipChip extends StatelessWidget {
  final int points;
  final VoidCallback onTap;
  const _CipChip({required this.points, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.account_tree_rounded,
                size: 16,
                color: Color(0xFF422006),
              ),
              const SizedBox(width: 6),
              Text(
                '$points',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF422006),
                ),
              ),
              const SizedBox(width: 3),
              const Text(
                'CIP',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF78350F),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryChip extends StatelessWidget {
  final String name;
  final String? statusBadge;
  final Color accentColor;
  final VoidCallback onTap;
  const _CountryChip({
    required this.name,
    this.statusBadge,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: 142,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.public_rounded,
                size: 15,
                color: Color.lerp(accentColor, Colors.white, 0.25),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  statusBadge != null ? '$name · $statusBadge' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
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
                  color: Color(0xFFCBD5E1),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              pct,
              style: TextStyle(
                fontSize: 10.5,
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
                  child: ColoredBox(color: Colors.white.withValues(alpha: 0.12)),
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

enum _GaugeMode { calm, glow, warning, critical }

class _RingGauge extends StatefulWidget {
  final double value;
  final Color color;
  final IconData icon;
  final _GaugeMode mode;
  final double size;
  final VoidCallback? onTap;

  const _RingGauge({
    required this.value,
    required this.color,
    required this.icon,
    required this.mode,
    this.size = 40,
    this.onTap,
  });

  @override
  State<_RingGauge> createState() => _RingGaugeState();
}

class _RingGaugeState extends State<_RingGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _RingGauge old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode) _sync();
  }

  void _sync() {
    switch (widget.mode) {
      case _GaugeMode.calm:
        _pulse.stop();
        _pulse.value = 1;
      case _GaugeMode.glow:
        _pulse.duration = const Duration(milliseconds: 1500);
        _pulse.repeat(reverse: true);
      case _GaugeMode.warning:
        _pulse.duration = const Duration(milliseconds: 650);
        _pulse.repeat(reverse: true);
      case _GaugeMode.critical:
        _pulse.duration = const Duration(milliseconds: 280);
        _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blink = widget.mode == _GaugeMode.warning ||
        widget.mode == _GaugeMode.critical;
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: widget.value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.square(widget.size),
                  painter: _RingPainter(
                    value: v,
                    color: widget.color,
                    pulse: _pulse,
                    glow: widget.mode == _GaugeMode.glow,
                    blink: blink,
                  ),
                ),
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, __) => Opacity(
                    opacity: blink ? 0.45 + 0.55 * _pulse.value : 1.0,
                    child: Icon(
                      widget.icon,
                      size: widget.size * 0.40,
                      color: widget.color,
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

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;
  final Animation<double> pulse;
  final bool glow;
  final bool blink;

  _RingPainter({
    required this.value,
    required this.color,
    required this.pulse,
    required this.glow,
    required this.blink,
  }) : super(repaint: pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const stroke = 4.5;
    final r = size.width / 2 - 4;
    final rect = Rect.fromCircle(center: c, radius: r);
    final p = pulse.value;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Colors.white.withValues(alpha: 0.12),
    );

    final sweep = 2 * math.pi * value;
    if (value <= 0.001) return;

    if (glow || blink) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke + 4
          ..color = color.withValues(alpha: 0.20 + 0.40 * p)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }

    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.max(sweep, 0.01),
          colors: [color.withValues(alpha: 0.55), color],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect)
        ..color = color.withValues(alpha: blink ? 0.5 + 0.5 * p : 1.0),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value ||
          old.color != color ||
          old.glow != glow ||
          old.blink != blink;
}

void _showGaugeInfo(BuildContext context, {required bool prestige}) {
  showDialog(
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
      title = 'Ekosistem 5 Pilar Kekuatan';
      subtitle = 'Keseimbangan pilar menentukan kelancaran Traktat Negara.';
      icon = Icons.language_rounded;
      accent = s.playerColor;
      ringValue = (hegemony / 0.65).clamp(0.0, 1.0);
      rows = [
        _StatBar(
          icon: Icons.public_rounded,
          label: 'Hegemoni dunia (target 65%)',
          pct: '${(hegemony * 100).toStringAsFixed(1)}%',
          value: (hegemony / 0.65).clamp(0.0, 1.0),
          from: Color.lerp(s.playerColor, Colors.white, 0.25)!,
          to: s.playerColor,
        ),
        const SizedBox(height: 8),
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
          : 'Jika riset AI penerjemah mencapai 100%, kampanye gagal.';
      icon = Icons.smart_toy_rounded;
      accent = ai >= 0.75 ? const Color(0xFFEF4444) : const Color(0xFFFBBF24);
      ringValue = ai.clamp(0.0, 1.0);
      final status = s.currentDate.year < 1985
          ? 'Pra-Komputasi'
          : (ai >= 0.9
          ? 'GAWAT'
          : (ai >= 0.75 ? 'Waspada' : (ai >= 0.5 ? 'Meningkat' : 'Aman')));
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
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.5)),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _RingGauge(
                    value: ringValue,
                    color: accent,
                    icon: icon,
                    mode: _GaugeMode.calm,
                    size: 52,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(10),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF94A3B8),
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
          Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFFCBD5E1)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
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

class _NewsTicker extends StatefulWidget {
  final List<(String, String)> items;
  final VoidCallback onTap;
  const _NewsTicker({required this.items, required this.onTap});

  @override
  State<_NewsTicker> createState() => _NewsTickerState();
}

class _NewsTickerState extends State<_NewsTicker>
    with SingleTickerProviderStateMixin {
  static const double _speed = 38;
  static const double _gap = 56;
  static const TextStyle _base = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  late final Ticker _ticker = createTicker(_onTick);
  final ValueNotifier<double> _offset = ValueNotifier<double>(0);
  Duration _prev = Duration.zero;
  double _contentW = 0;
  String _key = '';
  late TextSpan _span;

  @override
  void initState() {
    super.initState();
    _rebuildSpan();
  }

  @override
  void didUpdateWidget(covariant _NewsTicker old) {
    super.didUpdateWidget(old);
    _rebuildSpan();
  }

  void _rebuildSpan() {
    final shown = widget.items.take(6).toList();
    final key = shown.map((e) => '${e.$1}|${e.$2}').join('¦');
    if (key == _key) return;
    _key = key;
    final spans = <InlineSpan>[];
    for (final e in shown) {
      spans.add(TextSpan(
        text: '${e.$1}  ',
        style: const TextStyle(
          color: Color(0xFFFBBF24),
          fontWeight: FontWeight.w800,
        ),
      ));
      spans.add(TextSpan(text: e.$2));
      spans.add(const TextSpan(
        text: '      •      ',
        style: TextStyle(color: Color(0xFF64748B)),
      ));
    }
    _span = TextSpan(style: _base, children: spans);
    final tp = TextPainter(
      text: _span,
      maxLines: 1,
      textDirection: ui.TextDirection.ltr,
    )..layout();
    _contentW = tp.width;
    tp.dispose();
  }

  void _onTick(Duration e) {
    final dt = (e - _prev).inMicroseconds / 1e6;
    _prev = e;
    _offset.value = (_offset.value + _speed * dt) % (_contentW + _gap);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final empty = widget.items.isEmpty;
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.campaign_rounded,
              size: 15,
              color: Color(0xFFFBBF24),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: empty
                  ? const Text(
                'Belum ada kabar terbaru',
                style:
                TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
              )
                  : LayoutBuilder(
                builder: (context, box) {
                  final needsScroll = _contentW > box.maxWidth;
                  if (needsScroll && !_ticker.isActive) {
                    _prev = Duration.zero;
                    _ticker.start();
                  } else if (!needsScroll && _ticker.isActive) {
                    _ticker.stop();
                    _offset.value = 0;
                  }
                  if (!needsScroll) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Text.rich(
                        _span,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                      ),
                    );
                  }
                  final line =
                  Text.rich(_span, maxLines: 1, softWrap: false);
                  return ClipRect(
                    child: ValueListenableBuilder<double>(
                      valueListenable: _offset,
                      child: OverflowBox(
                        alignment: Alignment.centerLeft,
                        minWidth: 0,
                        maxWidth: double.infinity,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            line,
                            const SizedBox(width: _gap),
                            line,
                          ],
                        ),
                      ),
                      builder: (_, off, child) => Transform.translate(
                        offset: Offset(-off, 0),
                        child: child,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showNewsList(BuildContext context, List<(String, String)> items) {
  showDialog(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 340),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.campaign_rounded,
                    size: 18,
                    color: Color(0xFFFBBF24),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Kronik & Kabar Terbaru',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: items.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Belum ada kabar.',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                )
                    : ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                          text: '${items[i].$1}  ',
                          style: const TextStyle(
                            color: Color(0xFFFBBF24),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(text: items[i].$2),
                      ]),
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.3,
                        color: Colors.white,
                      ),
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

// ─────────────────────────────────────────────────────────────────────────────
//  KARTU EVENT / DILEMA KEBIJAKAN & KAWASAN
// ─────────────────────────────────────────────────────────────────────────────

class _CleanDilemmaDialog extends StatelessWidget {
  final DilemmaEvent dilemma;
  final int currentCIP;
  final Color playerColor;
  final ValueChanged<DilemmaOption> onSelect;

  const _CleanDilemmaDialog({
    super.key,
    required this.dilemma,
    required this.currentCIP,
    required this.playerColor,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final maxH = math.min(MediaQuery.of(context).size.height * 0.92, 470.0);
    final regionLabel = dilemma.macroRegion != null
        ? 'PERGOLAKAN KAWASAN • ${dilemma.macroRegion!.toUpperCase()}'
        : 'KEPUTUSAN KEBIJAKAN GLOBAL';

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - v)),
          child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxH),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 28,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              color: const Color(0xFFFAF7F0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)],
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                            ),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFBBF24)
                                    .withValues(alpha: 0.5),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Icon(
                            dilemma.macroRegion != null
                                ? Icons.public_rounded
                                : Icons.campaign_rounded,
                            size: 22,
                            color: const Color(0xFF422006),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                regionLabel,
                                style: const TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFFBBF24),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                dilemma.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                  height: 1.2,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.account_tree_rounded,
                                size: 13,
                                color: Color(0xFFFBBF24),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '$currentCIP CIP',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dilemma.description,
                            style: const TextStyle(
                              fontSize: 11.5,
                              height: 1.38,
                              color: Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'PILIH SIKAP ANDA',
                            style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 1.3,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 7),
                          for (int i = 0; i < dilemma.options.length; i++)
                            _OptionCard(
                              index: i,
                              option: dilemma.options[i],
                              playerColor: playerColor,
                              canAfford:
                              currentCIP >= dilemma.options[i].cipCost,
                              onTap: () => onSelect(dilemma.options[i]),
                            ),
                        ],
                      ),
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
}

class _OptionCard extends StatefulWidget {
  final int index;
  final DilemmaOption option;
  final Color playerColor;
  final bool canAfford;
  final VoidCallback onTap;

  const _OptionCard({
    required this.index,
    required this.option,
    required this.playerColor,
    required this.canAfford,
    required this.onTap,
  });

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final o = widget.option;
    final ok = widget.canAfford;
    final isTrait = o.isTraitOption;
    final triggersCrisis = o.triggeredCrisisId != null;

    final Color accent = isTrait
        ? const Color(0xFF16A34A)
        : (triggersCrisis
        ? const Color(0xFFDC2626)
        : const Color(0xFF0288D1));

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 340 + 80 * widget.index),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - v)),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GestureDetector(
          onTapDown: ok ? (_) => setState(() => _down = true) : null,
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: ok ? widget.onTap : null,
          child: AnimatedScale(
            scale: _down ? 0.975 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: Opacity(
              opacity: ok ? 1.0 : 0.55,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isTrait ? const Color(0xFFF0FDF4) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: ok
                        ? accent.withValues(alpha: isTrait ? 0.85 : 0.55)
                        : const Color(0xFFCBD5E1),
                    width: isTrait ? 1.8 : 1.4,
                  ),
                  boxShadow: ok
                      ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.14),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ok ? accent : const Color(0xFF94A3B8),
                      ),
                      child: isTrait
                          ? const Icon(
                        Icons.vpn_key_rounded,
                        size: 15,
                        color: Colors.white,
                      )
                          : (triggersCrisis
                          ? const Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                          : Text(
                        String.fromCharCode(65 + widget.index),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      )),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (o.traitBadge != null) ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 3),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                o.traitBadge!.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                          Text(
                            o.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            o.effectSummary,
                            style: TextStyle(
                              fontSize: 10.5,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CostChip(cost: o.cipCost, affordable: ok),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CostChip extends StatelessWidget {
  final int cost;
  final bool affordable;
  const _CostChip({required this.cost, required this.affordable});

  @override
  Widget build(BuildContext context) {
    final gain = cost < 0;
    final free = cost == 0;
    final Color bg = (free || gain)
        ? const Color(0xFFDCFCE7)
        : (affordable ? const Color(0xFFFEF3C7) : const Color(0xFFFEE2E2));
    final Color fg = (free || gain)
        ? const Color(0xFF166534)
        : (affordable ? const Color(0xFF92400E) : const Color(0xFF991B1B));
    final String label =
    gain ? '+${-cost} CIP' : (free ? 'Gratis' : '$cost CIP');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            (free || gain)
                ? Icons.check_rounded
                : (affordable
                ? Icons.account_tree_rounded
                : Icons.lock_outline_rounded),
            size: 12,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}