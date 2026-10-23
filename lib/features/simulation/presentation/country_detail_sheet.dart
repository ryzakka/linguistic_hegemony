import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../map/domain/map_event.dart';
import '../../tech_tree/presentation/tech_tree_controller.dart';
import '../domain/country.dart';
import '../domain/language_family.dart';
import '../domain/rival_language.dart';
import 'game_controller.dart';
import 'language_contest_card.dart';
import '../domain/doctrine_balance.dart';

class _Palette {
  const _Palette._();

  static const Color ink = Color(0xFF1E293B);
  static const Color inkDeep = Color(0xFF0F172A);
  static const Color slate = Color(0xFF475569);
  static const Color muted = Color(0xFF64748B);
  static const Color faint = Color(0xFF94A3B8);
  static const Color line = Color(0xFFE2E8F0);
  static const Color surface = Color(0xFFF1F5F9);
  static const Color surfaceDim = Color(0xFFF1F5F9);

  static const Color unaware = Color(0xFF0288D1);
  static const Color passive = Color(0xFFFFB300);
  static const Color fluent = Color(0xFFE53935);
  static const Color native = Color(0xFF43A047);

  static const Color positive = Color(0xFF2E7D32);
  static const Color negative = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFEF6C00);
}

final NumberFormat _compactFmt = NumberFormat.compact();

String _pct(double v, [int digits = 1]) =>
    '${(v * 100).toStringAsFixed(digits)}%';

Color _statusBadgeColor(OfficialLanguageStatus s) {
  switch (s) {
    case OfficialLanguageStatus.unrecognized:
      return const Color(0xFF64748B);
    case OfficialLanguageStatus.commercialAccess:
      return const Color(0xFF00897B);
    case OfficialLanguageStatus.electiveCurriculum:
      return const Color(0xFF1E88E5);
    case OfficialLanguageStatus.coOfficialState:
      return const Color(0xFF2E7D32);
  }
}

class _FitTop extends StatelessWidget {
  final Widget child;

  const _FitTop({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox(width: c.maxWidth, child: child),
      ),
    );
  }
}

class CountryDashboardDialog extends ConsumerStatefulWidget {
  final String countryId;

  const CountryDashboardDialog({
    super.key,
    required this.countryId,
  });

  @override
  ConsumerState<CountryDashboardDialog> createState() =>
      _CountryDashboardDialogState();
}

class _CountryDashboardDialogState
    extends ConsumerState<CountryDashboardDialog> {
  int _mainTab = 0;
  int _dataTab = 0;

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameControllerProvider);
    final techNodes = ref.watch(techTreeProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    final country = gameState.countries.firstWhere(
          (c) => c.id == widget.countryId,
      orElse: () => gameState.countries.first,
    );

    final hasTier1Tech = techNodes.any((t) =>
    t.isUnlocked &&
        (t.id == 'inst_academic_journals' ||
            t.id == 'inst_code_llm_corpus')) ||
        gameState.doctrine == LanguageDoctrine.technocratic ||
        (gameState.writingScript == WritingScript.logographic &&
            gameState.globalPrestige >= 36.0);

    final hasUnTreaty =
    techNodes.any((t) => t.isUnlocked && t.id == 'inst_un_treaty');
    final rawCeiling = country.calculateAdoptionCeiling(
      gameState.globalPrestige,
      hasTier1Tech,
      difficulty: gameState.difficulty,
    );
    final ceiling =
    (hasUnTreaty && !country.isBorderClosed) ? 1.0 : rawCeiling;

    final balance = DoctrineBalance.of(gameState.doctrine);
    final hasCoexistenceCharter = techNodes
        .any((t) => t.isUnlocked && t.id == 'soc_heritage_coexistence');
    final hasLoanwordMatrix =
    techNodes.any((t) => t.isUnlocked && t.id == 'ling_loanword_matrix');

    final lobbyCost =
    hasCoexistenceCharter ? max(3, balance.lobbyCost - 2) : balance.lobbyCost;
    final crisisCost = hasCoexistenceCharter ? 4 : 6;
    final coerceCost = balance.coerceCost;
    final mediaCost = gameState.mediaExpeditionCost;
    final standardizeCost = gameState.standardizeDialectCost;
    final playerColor = gameState.playerColor;

    final rawDistance = LinguisticMatrix.calculateDistance(
      gameState.playerFamily,
      country.nativeFamily,
    );
    final distance = hasLoanwordMatrix && rawDistance > 1.0
        ? max(1.0, rawDistance * 0.80)
        : rawDistance;

    final diagnostic = country.getStatusDiagnostic(
      gameState.globalPrestige,
      hasTier1Tech,
      difficulty: gameState.difficulty,
    );
    final languageName = gameState.languageName;
    final treatyCheck = controller.checkTreatyUpgrade(country.id);

    final size = MediaQuery.sizeOf(context);
    const inset = 12.0;
    final availW = size.width - inset * 2;
    final availH = size.height - inset * 2;
    final landscape = size.width >= 700 && size.width > size.height * 1.05;

    final double designW = landscape
        ? availW.clamp(860.0, 920.0).toDouble()
        : availW.clamp(340.0, 440.0).toDouble();
    final double designH = landscape
        ? availH.clamp(470.0, 520.0).toDouble()
        : availH.clamp(560.0, 700.0).toDouble();

    final hasRivals = gameState.rivals != null;
    final tabCount = hasRivals ? 5 : 4;
    final int dataTab = _dataTab.clamp(0, tabCount - 1).toInt();

    final mapPanel = _MapPanel(
      country: country,
      all: gameState.countries,
      playerColor: playerColor,
    );
    final kpiGrid = _KpiGrid(country: country, playerColor: playerColor);
    final dataPanel = _DataPanel(
      country: country,
      ceiling: ceiling,
      languageName: languageName,
      playerColor: playerColor,
      distance: distance,
      rivals: gameState.rivals,
      history: gameState.history,
      tabIndex: dataTab,
      onTab: (i) => setState(() => _dataTab = i),
    );
    final opsPanel = _OperationsPanel(
      country: country,
      culturalPoints: gameState.culturalPoints,
      crisisCost: crisisCost,
      mediaCost: mediaCost,
      standardizeCost: standardizeCost,
      coerceCost: coerceCost,
      lobbyCost: lobbyCost,
      treatyCheck: treatyCheck,
      onAdvanceTreaty: () => controller.advanceOfficialStatus(country.id),
      onResolveCrisis: () => controller.resolveCountryCrisis(country.id),
      onToggleCoerce: () => controller.toggleCoerciveDecree(country.id),
      onBoostMedia: () => controller.boostCountryMedia(country.id),
      onLobby: () => controller.lobbyCountryGovernment(country.id),
      onStandardize: () => controller.standardizeLocalDialect(country.id),
      onSabotage: () => controller.sabotageAiResearch(country.id),
      mediaBlockReason: controller.mediaBlockReason(country.id),
    );

    Widget body;
    if (landscape) {
      body = Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 10,
              child: Column(
                children: [
                  Expanded(child: mapPanel),
                  const SizedBox(height: 8),
                  kpiGrid,
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(flex: 12, child: dataPanel),
            const SizedBox(width: 10),
            Expanded(flex: 10, child: opsPanel),
          ],
        ),
      );
    } else {
      final Widget content;
      switch (_mainTab) {
        case 1:
          content = dataPanel;
          break;
        case 2:
          content = opsPanel;
          break;
        default:
          content = Column(
            children: [
              Expanded(child: mapPanel),
              const SizedBox(height: 8),
              kpiGrid,
            ],
          );
      }
      body = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: _SegmentedTabs(
              index: _mainTab,
              onChanged: (i) => setState(() => _mainTab = i),
              items: const [
                (Icons.map_rounded, 'Peta'),
                (Icons.insights_rounded, 'Data'),
                (Icons.gavel_rounded, 'Diplomasi & Aksi'),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: content,
            ),
          ),
        ],
      );
    }

    final card = Container(
      width: designW,
      height: designH,
      decoration: BoxDecoration(
        color: _Palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 26,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _HudHeader(
            country: country,
            diagnostic: diagnostic,
            playerColor: playerColor,
            compact: !landscape,
            onClose: () => Navigator.of(context).pop(),
          ),
          Expanded(child: body),
        ],
      ),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(inset),
      child: FittedBox(fit: BoxFit.scaleDown, child: card),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Card({required this.child, this.padding = const EdgeInsets.all(10)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _Palette.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _TagChip({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<(IconData, String)> items;

  const _SegmentedTabs({
    required this.index,
    required this.onChanged,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _Palette.line),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: i == index ? _Palette.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[i].$1,
                        size: 14,
                        color: i == index ? Colors.white : _Palette.muted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        items[i].$2,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: i == index ? Colors.white : _Palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HudHeader extends StatelessWidget {
  final Country country;
  final String diagnostic;
  final Color playerColor;
  final bool compact;
  final VoidCallback onClose;

  const _HudHeader({
    required this.country,
    required this.diagnostic,
    required this.playerColor,
    required this.compact,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    if (country.hasCrisis || country.isCoerced) {
      color = _Palette.negative;
      icon = Icons.crisis_alert_rounded;
    } else if (country.isBorderClosed || country.netDailyChange < 0) {
      color = _Palette.warning;
      icon = Icons.warning_amber_rounded;
    } else {
      color = Color.lerp(playerColor, Colors.black, 0.20)!;
      icon = Icons.insights_rounded;
    }

    final stColor = _statusBadgeColor(country.officialStatus);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _Palette.line)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(playerColor, _Palette.inkDeep, 0.35)!,
                  _Palette.inkDeep,
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              country.id,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        country.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 14.5 : 16.5,
                          fontWeight: FontWeight.w900,
                          color: _Palette.ink,
                          letterSpacing: 0.3,
                          height: 1.1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: stColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: stColor.withValues(alpha: 0.55)),
                      ),
                      child: Text(
                        country.officialStatus.label.toUpperCase(),
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          color: stColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(icon, size: 13, color: color),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        diagnostic,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkResponse(
            onTap: onClose,
            radius: 20,
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: _Palette.surfaceDim,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 18,
                color: _Palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPanel extends StatelessWidget {
  final Country country;
  final List<Country> all;
  final Color playerColor;

  const _MapPanel({
    required this.country,
    required this.all,
    required this.playerColor,
  });

  Widget _onMap(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(8),
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final resistanceHot = country.isCoerced || country.resistanceStage >= 2;
    final lightTint = Color.lerp(Colors.white, playerColor, 0.25)!;
    final stColor = _statusBadgeColor(country.officialStatus);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _Palette.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CountryMapPainter(
                country: country,
                all: all,
                playerColor: playerColor,
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                _onMap(_TagChip(
                  label: country.officialStatus.label,
                  color: stColor,
                  icon: Icons.verified_user_rounded,
                )),
                _onMap(_TagChip(
                  label: country.regionalBloc.label,
                  color: const Color(0xFF0288D1),
                  icon: Icons.groups_rounded,
                )),
                _onMap(_TagChip(
                  label: country.resistanceStageLabel,
                  color: resistanceHot
                      ? _Palette.negative
                      : const Color(0xFF7E57C2),
                  icon: Icons.shield_moon_rounded,
                )),
                if (country.hasCulturalWonder)
                  _onMap(const _TagChip(
                    label: 'Landmark',
                    color: Color(0xFFF57C00),
                    icon: Icons.account_balance_rounded,
                  )),
                if (country.isBorderClosed)
                  _onMap(const _TagChip(
                    label: 'Embargo',
                    color: _Palette.negative,
                    icon: Icons.block_rounded,
                  )),
              ],
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _onMap(
                  Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 32,
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: LinearGradient(
                              colors: [lightTint, playerColor],
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Adopsi ${_pct(country.adoptionRatio)}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: _Palette.slate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                _onMap(
                  Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (country.hasMajorAirport)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Icon(Icons.flight_rounded,
                                size: 14, color: Color(0xFF0288D1)),
                          ),
                        if (country.hasMajorSeaport)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Icon(Icons.directions_boat_rounded,
                                size: 14, color: Color(0xFF00897B)),
                          ),
                        if (country.hasLandTransit)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Icon(Icons.train_rounded,
                                size: 14, color: Color(0xFFE65100)),
                          ),
                        if (!country.hasMajorAirport &&
                            !country.hasMajorSeaport &&
                            !country.hasLandTransit)
                          const Text(
                            'Terisolasi',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _Palette.negative,
                            ),
                          ),
                      ],
                    ),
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

class _KpiGrid extends StatelessWidget {
  final Country country;
  final Color playerColor;

  const _KpiGrid({required this.country, required this.playerColor});

  @override
  Widget build(BuildContext context) {
    final delta = country.netDailyChange;
    final sign = delta > 0 ? '+' : '';
    final deltaColor = delta > 0
        ? _Palette.positive
        : (delta < 0 ? _Palette.negative : _Palette.muted);

    return SizedBox(
      height: 108,
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _KpiTile(
                    icon: Icons.public_rounded,
                    value: _compactFmt.format(country.totalPopulation),
                    caption: 'Populasi',
                    color: _Palette.unaware,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _KpiTile(
                    icon: Icons.record_voice_over_rounded,
                    value: _compactFmt.format(country.totalSpeakers),
                    caption: 'Simpatisan+ · ${_pct(country.adoptionRatio)}',
                    color: _Palette.passive,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _KpiTile(
                    icon: Icons.school_rounded,
                    value: _compactFmt.format(country.deepSpeakers),
                    caption: 'Fasih & L1 · ${_pct(country.deepFluencyRatio)}',
                    color: playerColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _KpiTile(
                    icon: delta < 0
                        ? Icons.trending_down_rounded
                        : Icons.trending_up_rounded,
                    value: '$sign${_compactFmt.format(delta)}',
                    caption: 'Pertumbuhan / tick',
                    color: deltaColor,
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

class _KpiTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String caption;
  final Color color;

  const _KpiTile({
    required this.icon,
    required this.value,
    required this.caption,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _Palette.line),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: color == _Palette.muted ? _Palette.ink : color,
                      height: 1.1,
                    ),
                  ),
                ),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: _Palette.muted,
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

class _DataPanel extends StatelessWidget {
  final Country country;
  final double ceiling;
  final String languageName;
  final Color playerColor;
  final num distance;
  final RivalWorld? rivals;
  final List<HistoricalSnapshot> history;
  final int tabIndex;
  final ValueChanged<int> onTab;

  const _DataPanel({
    required this.country,
    required this.ceiling,
    required this.languageName,
    required this.playerColor,
    required this.distance,
    required this.rivals,
    required this.history,
    required this.tabIndex,
    required this.onTab,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = <(IconData, String)>[
      (Icons.donut_large_rounded, 'Komunitas'),
      (Icons.bolt_rounded, 'Dinamika'),
      (Icons.radar_rounded, 'Struktur'),
      (Icons.show_chart_rounded, 'Sejarah'),
      if (rivals != null) (Icons.swap_horiz_rounded, 'Lawan'),
    ];

    Widget content;
    switch (tabIndex) {
      case 1:
        content = _DynamicsView(
          country: country,
          ceiling: ceiling,
          languageName: languageName,
          playerColor: playerColor,
          rivals: rivals,
        );
        break;
      case 2:
        content = _StructureView(
          country: country,
          distance: distance,
          playerColor: playerColor,
        );
        break;
      case 3:
        content = _TimelineView(history: history, playerColor: playerColor);
        break;
      case 4:
        content = _FitTop(
          child: LanguageContestCard(
            country: country,
            rivals: rivals!,
            languageName: languageName,
            playerColor: playerColor,
          ),
        );
        break;
      default:
        content = _SpeakersView(country: country, playerColor: playerColor);
    }

    return _Card(
      child: Column(
        children: [
          _ChipTabs(index: tabIndex, items: tabs, onChanged: onTab),
          const SizedBox(height: 10),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: KeyedSubtree(
                key: ValueKey(tabIndex),
                child: content,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipTabs extends StatelessWidget {
  final int index;
  final List<(IconData, String)> items;
  final ValueChanged<int> onChanged;

  const _ChipTabs({
    required this.index,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _Palette.surfaceDim,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: i == index ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: i == index
                        ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ]
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i].$1,
                        size: 15,
                        color: i == index ? _Palette.ink : _Palette.faint,
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          items[i].$2,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: i == index ? _Palette.ink : _Palette.faint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SpeakersView extends StatelessWidget {
  final Country country;
  final Color playerColor;

  const _SpeakersView({required this.country, required this.playerColor});

  @override
  Widget build(BuildContext context) {
    final total = country.totalPopulation;
    double share(num v) => total > 0 ? (v / total).toDouble() : 0.0;

    final legend = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatRow(
          color: _Palette.unaware,
          label: 'Belum Terjangkau',
          value: _compactFmt.format(country.unawarePopulation),
          share: share(country.unawarePopulation),
        ),
        _StatRow(
          color: _Palette.passive,
          label: 'Simpatisan & Konsumen Budaya',
          value: _compactFmt.format(country.passiveLearners),
          share: share(country.passiveLearners),
        ),
        _StatRow(
          color: _Palette.fluent,
          label: 'Komunitas Fasih & Profesional',
          value: _compactFmt.format(country.fluentSpeakers),
          share: share(country.fluentSpeakers),
        ),
        _StatRow(
          color: playerColor,
          label: 'Penutur Konstitusional (L1)',
          value: _compactFmt.format(country.nativeSpeakers),
          share: share(country.nativeSpeakers),
        ),
      ],
    );

    Widget donut(double side) => SizedBox(
      width: side,
      height: side,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, p, _) => CustomPaint(
                painter: _PopulationDonutPainter(
                  country: country,
                  nativeColor: playerColor,
                  progress: p,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(side * 0.2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'FASIH + L1',
                    style: TextStyle(
                      fontSize: 9,
                      color: _Palette.muted,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    _pct(country.deepFluencyRatio),
                    style: const TextStyle(
                      fontSize: 22,
                      color: _Palette.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    _compactFmt.format(country.totalPopulation),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: _Palette.faint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(builder: (context, c) {
      const legendH = 4 * 32.0;
      final byHeight = c.maxHeight - legendH - 10;
      final side = min(c.maxWidth, byHeight).clamp(90.0, 260.0).toDouble();
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          donut(side),
          const SizedBox(height: 10),
          legend,
        ],
      );
    });
  }
}

class _StatRow extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  final double share;

  const _StatRow({
    required this.color,
    required this.label,
    required this.value,
    required this.share,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _Palette.slate,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: _Palette.ink,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 48,
            padding: const EdgeInsets.symmetric(vertical: 3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              _pct(share),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DynamicsView extends StatelessWidget {
  final Country country;
  final double ceiling;
  final String languageName;
  final Color playerColor;
  final RivalWorld? rivals;

  const _DynamicsView({
    required this.country,
    required this.ceiling,
    required this.languageName,
    required this.playerColor,
    required this.rivals,
  });

  @override
  Widget build(BuildContext context) {
    return _FitTop(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MarkerBar(
            title:
            '$languageName (${country.officialStatus.shortBadge} • Atap ${(ceiling * 100).round()}%)',
            ratio: country.adoptionRatio,
            color: _Palette.passive,
            markers: [(ceiling, 'Atap ${(ceiling * 100).round()}%')],
          ),
          const SizedBox(height: 10),
          _MarkerBar(
            title: 'Kefasihan mendalam (Fasih + L1)',
            ratio: country.deepFluencyRatio,
            color: playerColor,
            markers: const [
              (0.38, 'Sekutu 38%'),
              (0.50, 'Dominan 50%'),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: _Palette.line),
          const SizedBox(height: 12),
          if (rivals != null)
            _MiniMetricBar(
              label: 'Tekanan Bahasa Pesaing',
              ratio: rivals!.pressureOn(country.id),
              color: const Color(0xFF5C6BC0),
            ),
          _MiniMetricBar(
            label: 'Gejolak Bawah Tanah (revolt @100%)',
            ratio: country.undergroundResistance,
            color: const Color(0xFFD32F2F),
          ),
          _MiniMetricBar(
            label: 'Ketahanan Nasionalisme / Purisme',
            ratio: country.linguisticPride,
            color: const Color(0xFFE65100),
          ),
          _MiniMetricBar(
            label: 'Fragmentasi Dialek Lokal',
            ratio: country.dialectDrift,
            color: const Color(0xFF8E24AA),
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _MarkerBar extends StatelessWidget {
  final String title;
  final double ratio;
  final Color color;
  final List<(double, String)> markers;

  const _MarkerBar({
    required this.title,
    required this.ratio,
    required this.color,
    required this.markers,
  });

  @override
  Widget build(BuildContext context) {
    final double r = ratio.clamp(0.0, 1.0).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _Palette.slate,
                ),
              ),
            ),
            Text(
              _pct(r),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          return SizedBox(
            height: 32,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: _Palette.line,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: r),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, _) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: v,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            gradient: LinearGradient(colors: [
                              Color.lerp(color, Colors.white, 0.35)!,
                              color,
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                for (final (v, label) in markers) ...[
                  Positioned(
                    left: (v.clamp(0.0, 1.0).toDouble() * w) - 1,
                    top: -2,
                    child: Container(
                      width: 2,
                      height: 14,
                      color: _Palette.inkDeep,
                    ),
                  ),
                  Positioned(
                    left: (v.clamp(0.0, 1.0).toDouble() * w - 45)
                        .clamp(0.0, max(0.0, w - 90))
                        .toDouble(),
                    top: 15,
                    width: 90,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: _Palette.muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _MiniMetricBar extends StatelessWidget {
  final String label;
  final double ratio;
  final Color color;
  final bool isLast;

  const _MiniMetricBar({
    required this.label,
    required this.ratio,
    required this.color,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final double target = ratio.clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _Palette.slate,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(ratio * 100).round()}%',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: _Palette.line,
              borderRadius: BorderRadius.circular(4),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: target),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      colors: [
                        Color.lerp(color, Colors.white, 0.35)!,
                        color,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StructureView extends StatelessWidget {
  final Country country;
  final num distance;
  final Color playerColor;

  const _StructureView({
    required this.country,
    required this.distance,
    required this.playerColor,
  });

  @override
  Widget build(BuildContext context) {
    final axes = <(String, double)>[
      ('Digital', country.digitalIndex),
      ('Ekonomi', country.economicPower),
      ('Kohesi', country.socialCohesion),
      ('Keterbukaan', country.culturalOpenness),
      ('Purisme', country.linguisticPride),
      ('Rival', country.rivalDominance),
    ];

    final radar = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => CustomPaint(
        size: Size.infinite,
        painter: _RadarPainter(
          axes: axes,
          accentColor: playerColor,
          progress: t,
        ),
      ),
    );

    final facts = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FactRow(
          label: 'Status',
          value: country.officialStatus.label,
          valueColor: _statusBadgeColor(country.officialStatus),
        ),
        _FactRow(label: 'Kawasan', value: country.macroRegion),
        _FactRow(
          label: 'Rumpun',
          value:
          '${country.nativeFamily.displayName} (${distance.toStringAsFixed(1)}x)',
        ),
        _FactRow(
          label: 'Tetangga',
          value: country.neighbors.isEmpty
              ? 'Tidak ada'
              : country.neighbors.join(' · '),
          isLast: true,
        ),
      ],
    );

    return LayoutBuilder(builder: (context, c) {
      return Column(
        children: [
          Expanded(child: radar),
          const SizedBox(height: 6),
          _FitTop(child: facts),
        ],
      );
    });
  }
}

class _FactRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isLast;

  const _FactRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: _Palette.surfaceDim)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _Palette.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: valueColor ?? _Palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeriesDef {
  final String label;
  final Color color;
  final double Function(HistoricalSnapshot) selector;

  const _SeriesDef(this.label, this.color, this.selector);
}

List<_SeriesDef> _buildTimelineSeries(Color playerColor) => [
  _SeriesDef('Simpatisan+', const Color(0xFFF59E0B), (s) => s.exposureRatio),
  _SeriesDef('Fasih + L1', playerColor, (s) => s.deepFluencyRatio),
  _SeriesDef('Riset AI', const Color(0xFFE53935), (s) => s.aiProgress),
];

class _TimelineView extends StatefulWidget {
  final List<HistoricalSnapshot> history;
  final Color playerColor;

  const _TimelineView({required this.history, required this.playerColor});

  @override
  State<_TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<_TimelineView> {
  final Set<int> _hidden = {};
  int? _hover;

  void _updateHover(double dx, double width) {
    final h = widget.history;
    if (h.length < 2) return;
    const left = _TimelinePainter.leftInset;
    const right = _TimelinePainter.rightInset;
    final chartW = max(width - left - right, 1.0);
    final double f = ((dx - left) / chartW).clamp(0.0, 1.0).toDouble();
    setState(() => _hover = (f * (h.length - 1)).round());
  }

  @override
  Widget build(BuildContext context) {
    final history = widget.history;
    final series = _buildTimelineSeries(widget.playerColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < series.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Flexible(
                child: _LegendToggle(
                  label: series[i].label,
                  color: series[i].color,
                  active: !_hidden.contains(i),
                  onTap: () => setState(() {
                    if (!_hidden.remove(i)) {
                      if (_hidden.length < series.length - 1) {
                        _hidden.add(i);
                      }
                    }
                  }),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: history.length < 2
              ? const Center(
            child: Text(
              'Belum ada cukup data riwayat',
              style: TextStyle(fontSize: 12, color: _Palette.faint),
            ),
          )
              : LayoutBuilder(builder: (context, c) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) =>
                  _updateHover(d.localPosition.dx, c.maxWidth),
              onHorizontalDragStart: (d) =>
                  _updateHover(d.localPosition.dx, c.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _updateHover(d.localPosition.dx, c.maxWidth),
              child: MouseRegion(
                onHover: (e) =>
                    _updateHover(e.localPosition.dx, c.maxWidth),
                onExit: (_) => setState(() => _hover = null),
                child: CustomPaint(
                  size: Size(c.maxWidth, c.maxHeight),
                  painter: _TimelinePainter(
                    history: history,
                    series: series,
                    hidden: _hidden,
                    hover: _hover,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        const Text(
          'Seluruh dunia · sentuh grafik untuk nilai, ketuk legenda untuk sembunyikan',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 9.5, color: _Palette.faint),
        ),
      ],
    );
  }
}

class _LegendToggle extends StatelessWidget {
  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  const _LegendToggle({
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.12) : _Palette.surfaceDim,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? color.withValues(alpha: 0.5) : _Palette.line,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: active ? color : _Palette.faint,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: active ? _Palette.ink : _Palette.faint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OperationsPanel extends StatelessWidget {
  final Country country;
  final num culturalPoints;
  final int crisisCost;
  final int mediaCost;
  final int standardizeCost;
  final int coerceCost;
  final int lobbyCost;
  final ({bool ok, int cost, String reason}) treatyCheck;
  final String? mediaBlockReason;
  final VoidCallback onAdvanceTreaty;
  final VoidCallback onResolveCrisis;
  final VoidCallback onToggleCoerce;
  final VoidCallback onBoostMedia;
  final VoidCallback onLobby;
  final VoidCallback onStandardize;
  final VoidCallback onSabotage;

  const _OperationsPanel({
    required this.country,
    required this.culturalPoints,
    this.crisisCost = 6,
    required this.mediaCost,
    required this.standardizeCost,
    required this.coerceCost,
    required this.lobbyCost,
    required this.treatyCheck,
    required this.mediaBlockReason,
    required this.onAdvanceTreaty,
    required this.onResolveCrisis,
    required this.onToggleCoerce,
    required this.onBoostMedia,
    required this.onLobby,
    required this.onStandardize,
    required this.onSabotage,
  });

  @override
  Widget build(BuildContext context) {
    _OpTile tile({
      required IconData icon,
      required String title,
      required String subtitle,
      required int cost,
      required Color color,
      required bool enabled,
      required VoidCallback onTap,
      bool wide = false,
    }) =>
        _OpTile(
          icon: icon,
          title: title,
          subtitle: subtitle,
          cost: cost,
          color: color,
          enabled: enabled,
          onTap: onTap,
          wide: wide,
        );

    final busy = country.isCampaignRunning;
    final st = country.officialStatus;

    final rows = <List<_OpTile>>[
      if (country.hasCrisis)
        [
          tile(
            icon: Icons.crisis_alert_rounded,
            title: country.activeCrisis.title,
            subtitle: 'Padamkan krisis & turunkan gejolak bawah tanah',
            cost: crisisCost,
            color: const Color(0xFFE53935),
            enabled: culturalPoints >= crisisCost,
            onTap: onResolveCrisis,
            wide: true,
          ),
        ]
      else
        [
          tile(
            icon: Icons.verified_user_rounded,
            title: st.nextTreatyTitle,
            subtitle: treatyCheck.reason,
            cost: treatyCheck.cost,
            color: const Color(0xFF00897B),
            enabled: treatyCheck.ok,
            onTap: onAdvanceTreaty,
            wide: true,
          ),
        ],
      [
        tile(
          icon: Icons.campaign_rounded,
          title: 'Ekspedisi Media',
          subtitle:
          mediaBlockReason ?? '25 tick · perluas simpatisan & buka izin niaga',
          cost: mediaCost,
          color: const Color(0xFF0288D1),
          enabled:
          culturalPoints >= mediaCost && !busy && mediaBlockReason == null,
          onTap: onBoostMedia,
        ),
        tile(
          icon: Icons.account_balance_rounded,
          title: 'Diplomasi Parlemen',
          subtitle: '30 tick · redakan purisme, gejolak & embargo',
          cost: lobbyCost,
          color: const Color(0xFF43A047),
          enabled: culturalPoints >= lobbyCost && !busy,
          onTap: onLobby,
        ),
      ],
      [
        tile(
          icon: Icons.verified_rounded,
          title: 'Sertifikasi Baku',
          subtitle: '25 tick · cetak komunitas fasih & redam dialek liar',
          cost: standardizeCost,
          color: const Color(0xFFF59E0B),
          enabled: culturalPoints >= standardizeCost &&
              !busy &&
              country.passiveLearners > 0,
          onTap: onStandardize,
        ),
        tile(
          icon: Icons.memory_rounded,
          title: 'Gugatan Korpus AI',
          subtitle: '35 tick · hambat riset AI Translator global -7%',
          cost: 15,
          color: const Color(0xFF5C6BC0),
          enabled: culturalPoints >= 15 && !busy,
          onTap: onSabotage,
        ),
      ],
      [
        tile(
          icon: country.isCoerced ? Icons.undo_rounded : Icons.gavel_rounded,
          title: country.isCoerced
              ? 'Cabut Dekrit Pemaksaan'
              : 'Dekrit Asimilasi Paksa',
          subtitle: country.isCoerced
              ? 'Hentikan paksaan agar tidak meletus pemberontakan'
              : (country.coercionCooldown > 0
              ? 'Jeda ${country.coercionCooldown} tick sebelum dekrit bisa dipasang lagi'
              : 'L1 melonjak 4x & jebol atap, tapi memicu gejolak & sanksi!'),
          cost: country.isCoerced ? 0 : coerceCost,
          color: const Color(0xFFB71C1C),
          enabled: country.isCoerced ||
              (culturalPoints >= coerceCost &&
                  country.totalSpeakers > 0 &&
                  country.coercionCooldown == 0),
          onTap: onToggleCoerce,
          wide: true,
        ),
      ],
    ];

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.gavel_rounded, size: 15, color: _Palette.faint),
              const SizedBox(width: 5),
              const Expanded(
                child: Text(
                  'TRAKTAT & OPERASI',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: _Palette.muted,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF388E3C).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome,
                        size: 12, color: Color(0xFF388E3C)),
                    const SizedBox(width: 4),
                    Text(
                      '$culturalPoints CIP',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF388E3C),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (busy) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2F1),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: const Color(0xFF00695C).withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timelapse_rounded,
                      size: 14, color: Color(0xFF00695C)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${country.activeCampaignName} · ${country.activeCampaignDays} tick',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF00695C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              children: [
                for (var r = 0; r < rows.length; r++) ...[
                  if (r > 0) const SizedBox(height: 6),
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < rows[r].length; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(child: rows[r][i]),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OpTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int cost;
  final Color color;
  final bool enabled;
  final bool wide;
  final VoidCallback onTap;

  const _OpTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.cost,
    required this.color,
    required this.enabled,
    required this.onTap,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconBox = Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: enabled ? color.withValues(alpha: 0.14) : _Palette.line,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: enabled ? color : _Palette.faint),
    );

    final costChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: enabled ? color : const Color(0xFFCBD5E1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        cost == 0 ? 'PENUH' : '$cost CIP',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );

    final titleText = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        height: 1.15,
        color: enabled ? _Palette.ink : _Palette.faint,
      ),
    );

    Text subText(int lines) => Text(
      subtitle,
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 9.5,
        height: 1.25,
        color: _Palette.muted,
      ),
    );

    return Material(
      color: enabled ? Colors.white : _Palette.surfaceDim,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: enabled ? color.withValues(alpha: 0.6) : Colors.black12,
          width: enabled ? 1.2 : 1,
        ),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        splashColor: color.withValues(alpha: 0.12),
        highlightColor: color.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: wide
              ? Row(
            children: [
              iconBox,
              const SizedBox(width: 8),
              Expanded(
                child: ClipRect(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleText,
                      const SizedBox(height: 2),
                      Flexible(child: subText(2)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              costChip,
            ],
          )
              : LayoutBuilder(builder: (context, c) {
            final roomy = c.maxHeight >= 96;
            final head = Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [iconBox, costChip],
            );
            if (roomy) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  head,
                  const SizedBox(height: 6),
                  titleText,
                  const SizedBox(height: 2),
                  Expanded(child: ClipRect(child: subText(3))),
                ],
              );
            }
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: c.maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [head, const SizedBox(height: 6), titleText],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _CountryMapPainter extends CustomPainter {
  final Country country;
  final List<Country> all;
  final Color playerColor;

  _CountryMapPainter({
    required this.country,
    required this.all,
    required this.playerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(
      bg,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE6F1F9), Color(0xFFD6E8F4)],
        ).createShader(bg),
    );
    canvas.save();
    canvas.clipRect(bg);

    double minLat = 90, maxLat = -90, minLon = 180, maxLon = -180;
    for (final poly in country.polygons) {
      for (final p in poly) {
        minLat = min(minLat, p[0]);
        maxLat = max(maxLat, p[0]);
        minLon = min(minLon, p[1]);
        maxLon = max(maxLon, p[1]);
      }
    }
    if (minLat > maxLat) {
      canvas.restore();
      return;
    }
    final spanLat = max(maxLat - minLat, 5.0);
    final spanLon = max(maxLon - minLon, 5.0);
    final cLat = (minLat + maxLat) / 2;
    final cLon = (minLon + maxLon) / 2;
    final scale =
    min(size.width / (spanLon * 1.55), size.height / (spanLat * 1.55));

    Offset proj(double lat, double lon) => Offset(
      size.width / 2 + (lon - cLon) * scale,
      size.height / 2 - (lat - cLat) * scale,
    );

    Path pathFor(Country c) {
      final path = Path();
      for (final poly in c.polygons) {
        if (poly.length < 3) continue;
        final first = proj(poly[0][0], poly[0][1]);
        path.moveTo(first.dx, first.dy);
        for (var i = 1; i < poly.length; i++) {
          final pt = proj(poly[i][0], poly[i][1]);
          path.lineTo(pt.dx, pt.dy);
        }
        path.close();
      }
      return path;
    }

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 0.8;
    final step = spanLon > 60 ? 30.0 : (spanLon > 20 ? 10.0 : 5.0);
    for (double lon = (minLon / step).floor() * step - step * 4;
    lon <= maxLon + step * 4;
    lon += step) {
      canvas.drawLine(proj(90, lon), proj(-90, lon), gridPaint);
    }
    for (double lat = (minLat / step).floor() * step - step * 4;
    lat <= maxLat + step * 4;
    lat += step) {
      canvas.drawLine(proj(lat, -180), proj(lat, 180), gridPaint);
    }

    final neighborIds = country.neighbors.toSet();
    final landPaint = Paint()..color = const Color(0xFFDDE5EC);
    final neighborPaint = Paint()..color = const Color(0xFFC7D3DF);
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeJoin = StrokeJoin.round;

    for (final c in all) {
      if (c.id == country.id) continue;
      final path = pathFor(c);
      final isNeighbor = neighborIds.contains(c.id);
      canvas.drawPath(path, isNeighbor ? neighborPaint : landPaint);
      canvas.drawPath(path, borderPaint);
    }

    final selPath = pathFor(country);
    final intensity =
    pow(country.adoptionRatio.clamp(0.0, 1.0), 0.6).toDouble();
    final lightTint = Color.lerp(Colors.white, playerColor, 0.22)!;
    final fill = Color.lerp(lightTint, playerColor, intensity)!;
    canvas.drawShadow(selPath, Colors.black.withValues(alpha: 0.5), 3, false);
    canvas.drawPath(selPath, Paint()..color = fill);
    canvas.drawPath(
      selPath,
      Paint()
        ..color = _Palette.inkDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );

    for (final c in all) {
      if (!neighborIds.contains(c.id)) continue;
      final pos = proj(c.labelCoord[0], c.labelCoord[1]);
      if (!bg.deflate(8).contains(pos)) continue;
      _drawText(
        canvas,
        c.id,
        pos,
        const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Color(0xFF64748B),
        ),
      );
    }

    final pin = proj(country.labelCoord[0], country.labelCoord[1]);
    canvas.drawCircle(
      pin,
      9,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.drawCircle(pin, 5, Paint()..color = playerColor);
    final label = TextPainter(
      text: TextSpan(
        text: country.name,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: _Palette.inkDeep,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 16);
    final lx = (pin.dx - label.width / 2)
        .clamp(6.0, max(6.0, size.width - label.width - 6))
        .toDouble();
    final ly = (pin.dy + 12).clamp(4.0, max(4.0, size.height - 22)).toDouble();
    final tagRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(lx - 5, ly - 2, label.width + 10, label.height + 4),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      tagRect,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
    label.paint(canvas, Offset(lx, ly));

    canvas.restore();

    canvas.drawRect(
      bg.deflate(0.5),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.06)
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawText(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CountryMapPainter old) =>
      old.country != country ||
          old.all != all ||
          old.playerColor != playerColor;
}

class _PopulationDonutPainter extends CustomPainter {
  final Country country;
  final Color nativeColor;
  final double progress;

  _PopulationDonutPainter({
    required this.country,
    required this.nativeColor,
    this.progress = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 22.0;
    final radius = min(size.width, size.height) / 2 - strokeWidth / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = _Palette.surfaceDim
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final total = country.totalPopulation.toDouble();
    if (total <= 0) return;

    final segments = [
      ((country.unawarePopulation / total) * 2 * pi, _Palette.unaware),
      ((country.passiveLearners / total) * 2 * pi, _Palette.passive),
      ((country.fluentSpeakers / total) * 2 * pi, _Palette.fluent),
      ((country.nativeSpeakers / total) * 2 * pi, nativeColor),
    ];
    final visibleCount = segments.where((s) => s.$1 > 0).length;
    final gap = visibleCount > 1 ? 0.04 : 0.0;

    double startAngle = -pi / 2;
    for (final (angle, color) in segments) {
      if (angle <= 0) continue;
      final sweep = angle * progress;
      final drawSweep = sweep - gap;
      if (drawSweep > 0) {
        canvas.drawArc(
          rect,
          startAngle + gap / 2,
          drawSweep,
          false,
          Paint()
            ..shader = SweepGradient(
              startAngle: startAngle,
              endAngle: startAngle + max(sweep, 0.001),
              colors: [Color.lerp(color, Colors.white, 0.22)!, color],
            ).createShader(rect)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth,
        );
      }
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PopulationDonutPainter old) =>
      old.progress != progress ||
          old.country != country ||
          old.nativeColor != nativeColor;
}

class _RadarPainter extends CustomPainter {
  final List<(String, double)> axes;
  final Color accentColor;
  final double progress;

  _RadarPainter({
    required this.axes,
    required this.accentColor,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final n = axes.length;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2 - 56, size.height / 2 - 24);
    if (radius <= 10) return;

    Offset pt(int i, double f) {
      final a = -pi / 2 + (2 * pi * i / n);
      return center + Offset(cos(a), sin(a)) * (radius * f);
    }

    final ring = Paint()
      ..color = _Palette.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var k = 1; k <= 4; k++) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = pt(i, k / 4);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, ring);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, pt(i, 1), ring);
    }

    final data = Path();
    for (var i = 0; i < n; i++) {
      final p = pt(i, axes[i].$2.clamp(0.0, 1.0).toDouble() * progress);
      i == 0 ? data.moveTo(p.dx, p.dy) : data.lineTo(p.dx, p.dy);
    }
    data.close();
    canvas.drawPath(
      data,
      Paint()..color = accentColor.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      data,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );

    final deepAccent = Color.lerp(accentColor, Colors.black, 0.25)!;

    for (var i = 0; i < n; i++) {
      final double v = axes[i].$2.clamp(0.0, 1.0).toDouble();
      final p = pt(i, v * progress);
      canvas.drawCircle(p, 4, Paint()..color = Colors.white);
      canvas.drawCircle(p, 3, Paint()..color = accentColor);

      final tp = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${axes[i].$1}\n',
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: _Palette.slate,
              ),
            ),
            TextSpan(
              text: '${(v * 100).round()}%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: deepAccent,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      final lp = pt(i, 1.0);
      final dir = (lp - center);
      final dist = dir.distance == 0 ? 1.0 : dir.distance;
      final off = lp + dir / dist * 6;
      final dx = off.dx - tp.width / 2 + (dir.dx / dist) * (tp.width / 2);
      final dy = off.dy - tp.height / 2 + (dir.dy / dist) * (tp.height / 2);
      tp.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.progress != progress ||
          old.axes != axes ||
          old.accentColor != accentColor;
}

class _TimelinePainter extends CustomPainter {
  final List<HistoricalSnapshot> history;
  final List<_SeriesDef> series;
  final Set<int> hidden;
  final int? hover;

  _TimelinePainter({
    required this.history,
    required this.series,
    required this.hidden,
    required this.hover,
  });

  static const double leftInset = 34;
  static const double rightInset = 10;
  static const double _topInset = 8;
  static const double _bottomInset = 22;

  @override
  void paint(Canvas canvas, Size size) {
    final chart = Rect.fromLTWH(
      leftInset,
      _topInset,
      max(size.width - leftInset - rightInset, 1),
      max(size.height - _topInset - _bottomInset, 1),
    );

    final gridPaint = Paint()
      ..color = _Palette.line
      ..strokeWidth = 1.0;

    for (var i = 0; i <= 4; i++) {
      final f = i / 4;
      final y = chart.bottom - chart.height * f;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: '${(f * 100).round()}%',
          style: const TextStyle(fontSize: 9.5, color: _Palette.faint),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(chart.left - tp.width - 6, y - tp.height / 2));
    }

    void xLabel(String text, double x, {bool alignRight = false}) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(fontSize: 9.5, color: _Palette.faint),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(alignRight ? x - tp.width : x, chart.bottom + 6),
      );
    }

    xLabel('1900', chart.left);
    xLabel('Terkini', chart.right, alignRight: true);

    if (history.length < 2) return;

    double xAt(int i) => chart.left + (i / (history.length - 1)) * chart.width;
    double yAt(double v) =>
        chart.bottom - v.clamp(0.0, 1.0).toDouble() * chart.height;

    for (var s = 0; s < series.length; s++) {
      if (hidden.contains(s)) continue;
      final def = series[s];
      final path = Path();
      Offset last = Offset.zero;
      for (var i = 0; i < history.length; i++) {
        final p = Offset(xAt(i), yAt(def.selector(history[i])));
        last = p;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }

      final area = Path.from(path)
        ..lineTo(chart.right, chart.bottom)
        ..lineTo(chart.left, chart.bottom)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              def.color.withValues(alpha: 0.18),
              def.color.withValues(alpha: 0.0),
            ],
          ).createShader(chart),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = def.color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.4,
      );
      canvas.drawCircle(
        last,
        5,
        Paint()..color = def.color.withValues(alpha: 0.25),
      );
      canvas.drawCircle(last, 3, Paint()..color = def.color);
    }

    final h = hover;
    if (h != null && h >= 0 && h < history.length) {
      final x = xAt(h);
      canvas.drawLine(
        Offset(x, chart.top),
        Offset(x, chart.bottom),
        Paint()
          ..color = _Palette.slate.withValues(alpha: 0.5)
          ..strokeWidth = 1,
      );

      final lines = <(String, Color)>[];
      for (var s = 0; s < series.length; s++) {
        if (hidden.contains(s)) continue;
        final def = series[s];
        final v = def.selector(history[h]);
        canvas.drawCircle(
          Offset(x, yAt(v)),
          4.5,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(Offset(x, yAt(v)), 3.2, Paint()..color = def.color);
        lines.add(('${def.label}  ${_pct(v)}', def.color));
      }

      final painters = [
        for (final l in lines)
          TextPainter(
            text: TextSpan(
              text: l.$1,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: l.$2,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout(),
      ];
      final boxW = painters.fold<double>(0, (m, p) => max(m, p.width)) + 16;
      final boxH = painters.fold<double>(0, (m, p) => m + p.height + 2) + 10;
      var bx = x + 10;
      if (bx + boxW > size.width - 2) bx = x - 10 - boxW;
      bx = max(bx, 2.0);
      final by = chart.top + 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, boxW, boxH),
          const Radius.circular(8),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.96),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, boxW, boxH),
          const Radius.circular(8),
        ),
        Paint()
          ..color = _Palette.line
          ..style = PaintingStyle.stroke,
      );
      var ty = by + 5;
      for (final p in painters) {
        p.paint(canvas, Offset(bx + 8, ty));
        ty += p.height + 2;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter old) => true;
}