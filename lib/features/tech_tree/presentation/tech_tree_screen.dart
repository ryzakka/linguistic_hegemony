import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../simulation/presentation/game_controller.dart';
import '../domain/tech_node.dart';
import 'tech_tree_controller.dart';

class _Layout {
  const _Layout._();

  static const double tabBarHeight = 46;
  static const double bottomBarHeight = 58;
  static const double specimenReserve = 42;
  static const double graphRightFactor = 0.36;
  static const double specimenRightFactor = 0.37;
  static const double detailWidthFactor = 0.34;
  static const double hexSize = 56;
}

class _Palette {
  const _Palette._();

  static const Color ink = Color(0xFF1E293B);
  static const Color slate = Color(0xFF475569);
  static const Color muted = Color(0xFF64748B);
  static const Color disabled = Color(0xFF94A3B8);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color success = Color(0xFF2E7D32);
  static const Color successSoft = Color(0xFFE8F5E9);
  static const Color danger = Color(0xFFD32F2F);
  static const Color gold = Color(0xFFFFB300);
  static const Color navy = Color(0xFF0F1E2E);
  static const Color navyLight = Color(0xFF1E344B);
  static const Color navyTrack = Color(0xFF263B52);
}

class _CategoryStyle {
  final String title;
  final IconData icon;
  final Color color;
  final List<Color> background;

  const _CategoryStyle({
    required this.title,
    required this.icon,
    required this.color,
    required this.background,
  });

  static const linguistics = _CategoryStyle(
    title: 'Standar & Pedagogi',
    icon: Icons.menu_book_rounded,
    color: Color(0xFF43A047),
    background: [Color(0xFF81D4FA), Color(0xFFE1F5FE)],
  );
  static const vectors = _CategoryStyle(
    title: 'Jaringan & Media',
    icon: Icons.hub_rounded,
    color: Color(0xFF0288D1),
    background: [Color(0xFF4FC3F7), Color(0xFF0288D1)],
  );
  static const institutional = _CategoryStyle(
    title: 'Regulasi & Sains',
    icon: Icons.account_balance_rounded,
    color: Color(0xFF5C6BC0),
    background: [Color(0xFF9FA8DA), Color(0xFFE8EAF6)],
  );
  static const sociocultural = _CategoryStyle(
    title: 'Diplomasi & Koeksistensi',
    icon: Icons.diversity_3_rounded,
    color: Color(0xFF00897B),
    background: [Color(0xFF80CBC4), Color(0xFFE0F2F1)],
  );

  static const List<TechCategory> order = [
    TechCategory.linguistics,
    TechCategory.vectors,
    TechCategory.institutional,
    TechCategory.sociocultural,
  ];

  static _CategoryStyle of(TechCategory category) => switch (category) {
    TechCategory.linguistics => linguistics,
    TechCategory.vectors => vectors,
    TechCategory.institutional => institutional,
    _ => sociocultural,
  };
}

enum _NodeState { unlocked, available, locked }

String _signed(num value) {
  final v = value.round();
  return v > 0 ? '+$v' : '$v';
}

Path _hexPath(Offset center, double radius) {
  final path = Path();
  for (int i = 0; i < 6; i++) {
    final angle = (pi / 3 * i) - (pi / 2);
    final pt = Offset(
      center.dx + radius * cos(angle),
      center.dy + radius * sin(angle),
    );
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  return path;
}

class TechTreeScreen extends ConsumerStatefulWidget {
  const TechTreeScreen({super.key});

  @override
  ConsumerState<TechTreeScreen> createState() => _TechTreeScreenState();
}

class _TechTreeScreenState extends ConsumerState<TechTreeScreen> {
  TechCategory _selectedTab = TechCategory.vectors;
  String? _selectedNodeId;

  static const Map<String, Offset> _hexPositions = {
    'ling_lexicon_codex': Offset(0.14, 0.50),
    'ling_slang_flexibility': Offset(0.30, 0.25),
    'ling_pedagogical_grammar': Offset(0.30, 0.75),
    'ling_loanword_matrix': Offset(0.48, 0.22),
    'ling_technical_neologism': Offset(0.48, 0.78),
    'ling_typewriter_unicode': Offset(0.66, 0.34),
    'ling_braille_sign': Offset(0.66, 0.70),
    'ling_universal_grammar': Offset(0.84, 0.50),
    'vec_rail_telegraph': Offset(0.14, 0.50),
    'vec_maritime_shipping': Offset(0.30, 0.25),
    'vec_radio_gramophone': Offset(0.30, 0.75),
    'vec_commercial_aviation': Offset(0.48, 0.22),
    'vec_global_pop_wave': Offset(0.48, 0.76),
    'vec_fansub_network': Offset(0.66, 0.34),
    'vec_literary_nobel': Offset(0.66, 0.70),
    'vec_dubbing_monopoly': Offset(0.84, 0.50),
    'inst_consular_schools': Offset(0.14, 0.50),
    'inst_maritime_law': Offset(0.30, 0.26),
    'inst_academic_journals': Offset(0.30, 0.74),
    'inst_icao_telekom': Offset(0.48, 0.24),
    'inst_central_bank': Offset(0.48, 0.62),
    'inst_school_mandate': Offset(0.66, 0.32),
    'inst_code_llm_corpus': Offset(0.66, 0.76),
    'inst_un_treaty': Offset(0.85, 0.50),
    'soc_polite_neutrality': Offset(0.14, 0.50),
    'soc_folklore_translation': Offset(0.30, 0.26),
    'soc_culinary_tourism': Offset(0.30, 0.74),
    'soc_bilingual_signage': Offset(0.48, 0.50),
    'soc_interfaith_liturgy': Offset(0.48, 0.20),
    'soc_mixed_marriage': Offset(0.66, 0.72),
    'soc_heritage_coexistence': Offset(0.66, 0.30),
    'soc_global_identity': Offset(0.85, 0.50),
  };

  static const Map<String, IconData> _nodeIcons = {
    'ling_lexicon_codex': Icons.menu_book_rounded,
    'ling_slang_flexibility': Icons.forum_rounded,
    'ling_pedagogical_grammar': Icons.school_rounded,
    'ling_loanword_matrix': Icons.compare_arrows_rounded,
    'ling_technical_neologism': Icons.verified_rounded,
    'ling_typewriter_unicode': Icons.keyboard_alt_rounded,
    'ling_braille_sign': Icons.pan_tool_rounded,
    'ling_universal_grammar': Icons.psychology_rounded,
    'vec_rail_telegraph': Icons.train_rounded,
    'vec_maritime_shipping': Icons.directions_boat_rounded,
    'vec_radio_gramophone': Icons.radio_rounded,
    'vec_commercial_aviation': Icons.flight_takeoff_rounded,
    'vec_global_pop_wave': Icons.live_tv_rounded,
    'vec_fansub_network': Icons.vpn_key_rounded,
    'vec_literary_nobel': Icons.workspace_premium_rounded,
    'vec_dubbing_monopoly': Icons.ondemand_video_rounded,
    'inst_consular_schools': Icons.location_city_rounded,
    'inst_maritime_law': Icons.gavel_rounded,
    'inst_academic_journals': Icons.science_rounded,
    'inst_icao_telekom': Icons.radar_rounded,
    'inst_central_bank': Icons.account_balance_wallet_rounded,
    'inst_school_mandate': Icons.history_edu_rounded,
    'inst_code_llm_corpus': Icons.terminal_rounded,
    'inst_un_treaty': Icons.account_balance_rounded,
    'soc_polite_neutrality': Icons.handshake_rounded,
    'soc_folklore_translation': Icons.local_fire_department_rounded,
    'soc_culinary_tourism': Icons.restaurant_rounded,
    'soc_bilingual_signage': Icons.signpost_rounded,
    'soc_interfaith_liturgy': Icons.self_improvement_rounded,
    'soc_mixed_marriage': Icons.family_restroom_rounded,
    'soc_heritage_coexistence': Icons.park_rounded,
    'soc_global_identity': Icons.public_rounded,
  };

  void _selectTab(TechCategory category) {
    setState(() {
      _selectedTab = category;
      _selectedNodeId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final techNodes = ref.watch(techTreeProvider);
    final gameState = ref.watch(gameControllerProvider);
    final techController = ref.read(techTreeProvider.notifier);

    final unlockedIds =
    techNodes.where((n) => n.isUnlocked).map((n) => n.id).toSet();

    final categoryNodes =
    techNodes.where((n) => n.category == _selectedTab).toList();

    final selectedNode = categoryNodes.firstWhere(
          (n) => n.id == _selectedNodeId,
      orElse: () => categoryNodes.first,
    );

    final canUnlock =
    techController.canUnlockNode(selectedNode, gameState.globalPrestige);
    final canRevert = techController.canRevertNode(selectedNode);
    final dynamicCost = techController.getEffectiveCost(selectedNode);
    final refundAmt = techController.getRefundAmount(selectedNode);
    final canAfford = gameState.culturalPoints >= dynamicCost;
    final synergyReason = techController.getDoctrineSynergyReason(selectedNode);
    final aheadOfEra = techController.isAheadOfEra(selectedNode);

    final double sign = selectedNode.isUnlocked ? -1.0 : 1.0;
    final double previewViralityDelta =
        (selectedNode.viralityPoints * sign) / 100.0;
    final double previewPrestigeDelta =
        (selectedNode.prestigeBoost * sign) / 100.0;
    final double previewCommercialDelta =
        (selectedNode.commercialPoints * sign) / 100.0;
    final double previewPedagogyDelta =
        (selectedNode.pedagogyPoints * sign) / 100.0;
    final double previewDominanceDelta =
        (selectedNode.dominancePoints * sign) / 100.0;
    final double previewDriftDelta = (selectedNode.driftDelta * sign) / 100.0;
    final double previewThreatDelta = selectedNode.threatDelta * sign;

    final style = _CategoryStyle.of(_selectedTab);
    final Color themeColor = style.color;
    final media = MediaQuery.of(context);
    final double screenWidth = media.size.width - media.padding.horizontal;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              selected: _selectedTab,
              currentYear: gameState.currentDate.year,
              onSelect: _selectTab,
              onClose: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ScenicBackgroundPainter(
                        category: _selectedTab,
                        nodes: categoryNodes,
                        positions: _hexPositions,
                        themeColor: themeColor,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 6,
                    right: screenWidth * _Layout.graphRightFactor + 8,
                    child: _EraColumnsBanner(
                      currentYear: gameState.currentDate.year,
                      themeColor: themeColor,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: _Layout.specimenReserve,
                    right: screenWidth * _Layout.graphRightFactor,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          clipBehavior: Clip.none,
                          children: categoryNodes.map((node) {
                            final rel = _hexPositions[node.id] ??
                                const Offset(0.5, 0.5);
                            final dx = rel.dx * constraints.maxWidth;
                            final dy = rel.dy * constraints.maxHeight;
                            final isSelected = node.id == selectedNode.id;
                            final unlockable = techController.canUnlockNode(
                              node,
                              gameState.globalPrestige,
                            );
                            final hasSynergy =
                                techController.getDoctrineSynergyReason(node) !=
                                    null;

                            return Positioned(
                              left: dx - _Layout.hexSize / 2,
                              top: dy - _Layout.hexSize / 2,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () =>
                                    setState(() => _selectedNodeId = node.id),
                                child: _HexagonNodeWidget(
                                  node: node,
                                  icon: _nodeIcons[node.id] ??
                                      Icons.auto_awesome_rounded,
                                  themeColor: themeColor,
                                  isSelected: isSelected,
                                  isUnlockable: unlockable,
                                  hasSynergy: hasSynergy,
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 8,
                    right: screenWidth * _Layout.specimenRightFactor,
                    child: _SpecimenBar(
                      title:
                      'Spesimen ${gameState.languageName} [${gameState.identityBadge}]',
                      text: gameState.generateLiveSpecimen(unlockedIds),
                      themeColor: themeColor,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    bottom: 8,
                    right: 14,
                    width: screenWidth * _Layout.detailWidthFactor,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      layoutBuilder: (current, previous) => Stack(
                        fit: StackFit.expand,
                        children: [...previous, if (current != null) current],
                      ),
                      child: _NodeDetailCard(
                        key: ValueKey(
                          '${selectedNode.id}-${selectedNode.isUnlocked}',
                        ),
                        node: selectedNode,
                        icon: _nodeIcons[selectedNode.id] ??
                            Icons.auto_awesome_rounded,
                        themeColor: themeColor,
                        categoryLabel: style.title,
                        currentPrestige: gameState.globalPrestige,
                        currentCommercial: gameState.globalCommercial,
                        currentPedagogy: gameState.globalPedagogy,
                        currentDiplomacy: gameState.globalDominance,
                        currentYear: gameState.currentDate.year,
                        synergyReason: synergyReason,
                        aheadOfEra: aheadOfEra,
                        canUnlock: canUnlock,
                        canAfford: canAfford,
                        canRevert: canRevert,
                        cost: dynamicCost,
                        refund: refundAmt,
                        onUnlock: () =>
                            techController.unlockNode(selectedNode.id),
                        onRevert: () =>
                            techController.revertNode(selectedNode.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // BILAH BAWAH MATRIKS 7 DIMENSI EKOSISTEM BAHASA
            _StatsBar(
              culturalPoints: gameState.culturalPoints,
              virality: gameState.globalVirality / 100.0,
              viralityDelta: previewViralityDelta,
              prestige: gameState.globalPrestige / 100.0,
              prestigeDelta: previewPrestigeDelta,
              commercial: gameState.globalCommercial / 100.0,
              commercialDelta: previewCommercialDelta,
              pedagogy: gameState.globalPedagogy / 100.0,
              pedagogyDelta: previewPedagogyDelta,
              dominance: gameState.globalDominance / 100.0,
              dominanceDelta: previewDominanceDelta,
              drift: gameState.globalDriftRisk / 100.0,
              driftDelta: previewDriftDelta,
              threat: gameState.globalThreat,
              threatDelta: previewThreatDelta,
            ),
          ],
        ),
      ),
    );
  }
}

class _EraColumnsBanner extends StatelessWidget {
  final int currentYear;
  final Color themeColor;

  const _EraColumnsBanner({
    required this.currentYear,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    const eras = [
      ('ERA I • 1900+', 1900),
      ('ERA II • 1945+', 1945),
      ('ERA III • 1985+', 1985),
      ('ERA IV • 2015+', 2015),
    ];
    return IgnorePointer(
      child: Row(
        children: [
          for (final (label, yr) in eras)
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: currentYear >= yr
                      ? Colors.white.withValues(alpha: 0.85)
                      : Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: currentYear >= yr
                        ? themeColor.withValues(alpha: 0.45)
                        : Colors.white.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    color: currentYear >= yr ? themeColor : Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final TechCategory selected;
  final int currentYear;
  final ValueChanged<TechCategory> onSelect;
  final VoidCallback onClose;

  const _TopBar({
    required this.selected,
    required this.currentYear,
    required this.onSelect,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _Layout.tabBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _Palette.navy.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'TAHUN $currentYear',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: _Palette.ink,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < _CategoryStyle.order.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      _TopTabButton(
                        style: _CategoryStyle.of(_CategoryStyle.order[i]),
                        isSelected: selected == _CategoryStyle.order[i],
                        onTap: () => onSelect(_CategoryStyle.order[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: 32,
            child: IconButton(
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
              tooltip: 'Tutup',
              icon: const Icon(
                Icons.close_rounded,
                size: 24,
                color: _Palette.ink,
              ),
              onPressed: onClose,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopTabButton extends StatelessWidget {
  final _CategoryStyle style;
  final bool isSelected;
  final VoidCallback onTap;

  const _TopTabButton({
    required this.style,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = style.color;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color:
          isSelected ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
            isSelected ? color.withValues(alpha: 0.55) : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              style.icon,
              size: 16,
              color: isSelected ? color : _Palette.disabled,
            ),
            const SizedBox(width: 6),
            Text(
              style.title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? color : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecimenBar extends StatelessWidget {
  final String title;
  final String text;
  final Color themeColor;

  const _SpecimenBar({
    required this.title,
    required this.text,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: themeColor.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: themeColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.record_voice_over_rounded,
              size: 14,
              color: themeColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.normal,
                      color: themeColor,
                    ),
                  ),
                  TextSpan(text: '“$text”'),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w700,
                color: _Palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NodeDetailCard extends StatelessWidget {
  final TechNode node;
  final IconData icon;
  final Color themeColor;
  final String categoryLabel;
  final num currentPrestige;
  final num currentCommercial;
  final num currentPedagogy;
  final num currentDiplomacy;
  final int currentYear;
  final String? synergyReason;
  final bool aheadOfEra;
  final bool canUnlock;
  final bool canAfford;
  final bool canRevert;
  final num cost;
  final num refund;
  final VoidCallback onUnlock;
  final VoidCallback onRevert;

  const _NodeDetailCard({
    super.key,
    required this.node,
    required this.icon,
    required this.themeColor,
    required this.categoryLabel,
    required this.currentPrestige,
    required this.currentCommercial,
    required this.currentPedagogy,
    required this.currentDiplomacy,
    required this.currentYear,
    this.synergyReason,
    this.aheadOfEra = false,
    required this.canUnlock,
    required this.canAfford,
    required this.canRevert,
    required this.cost,
    required this.refund,
    required this.onUnlock,
    required this.onRevert,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    themeColor,
                    Color.lerp(themeColor, Colors.white, 0.45)!,
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 6),
                    Expanded(child: _buildBody()),
                    const Divider(height: 10, color: _Palette.divider),
                    ..._buildRequirement(),
                    _buildAction(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final String statusText;
    final Color statusColor;
    if (node.isUnlocked) {
      statusText = 'DISAHKAN';
      statusColor = _Palette.success;
    } else if (canUnlock) {
      statusText = 'SIAP';
      statusColor = themeColor;
    } else {
      statusText = 'TERKUNCI';
      statusColor = _Palette.muted;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: themeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: themeColor.withValues(alpha: 0.35)),
          ),
          child: Icon(icon, size: 21, color: themeColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                node.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                  color: _Palette.ink,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: _Palette.ink.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      node.eraRoman,
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        color: _Palette.slate,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (node.unlockTag != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: _Palette.gold.withValues(alpha: 0.65)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bolt_rounded,
                      size: 13, color: Color(0xFFF57C00)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      node.unlockTag!,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFE65100),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (synergyReason != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              decoration: BoxDecoration(
                color: _Palette.successSoft,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: _Palette.success.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.discount_rounded,
                      size: 12, color: _Palette.success),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      synergyReason!,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: _Palette.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Text(
            node.description,
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.35,
              color: _Palette.slate,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              if (node.viralityPoints != 0)
                _DeltaBadge(
                  label: 'Daya Tarik ${_signed(node.viralityPoints)}',
                  color: const Color(0xFFE91E63),
                ),
              if (node.prestigeBoost != 0)
                _DeltaBadge(
                  label: 'Akademik ${_signed(node.prestigeBoost)}',
                  color: const Color(0xFF0288D1),
                ),
              if (node.commercialPoints != 0)
                _DeltaBadge(
                  label: 'Niaga ${_signed(node.commercialPoints)}',
                  color: const Color(0xFF00897B),
                ),
              if (node.pedagogyPoints != 0)
                _DeltaBadge(
                  label: 'Pedagogis ${_signed(node.pedagogyPoints)}',
                  color: const Color(0xFF43A047),
                ),
              if (node.dominancePoints != 0)
                _DeltaBadge(
                  label: 'Diplomasi ${_signed(node.dominancePoints)}',
                  color: const Color(0xFFF57C00),
                ),
              if (node.driftDelta != 0)
                _DeltaBadge(
                  label: 'Dialek ${_signed(node.driftDelta)}',
                  color: node.driftDelta > 0
                      ? const Color(0xFF8E24AA)
                      : const Color(0xFF2E7D32),
                ),
              if (node.threatDelta != 0)
                _DeltaBadge(
                  label: 'Gesekan ${_signed(node.threatDelta * 100)}%',
                  color: node.threatDelta > 0
                      ? const Color(0xFFD32F2F)
                      : const Color(0xFF2E7D32),
                ),
              if (node.aiSlowdownRate > 0)
                _DeltaBadge(
                  label: 'Perisai AI -${(node.aiSlowdownRate * 100).round()}%',
                  color: const Color(0xFF3949AB),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reqChip(String label, num cur, num req) {
    final met = cur >= req;
    final color = met ? _Palette.success : _Palette.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$label ${cur.round()}/${req.round()}',
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  List<Widget> _buildRequirement() {
    final widgets = <Widget>[];

    if (!node.isUnlocked) {
      final reqChips = <Widget>[
        if (node.requiredPrestige > 0)
          _reqChip('Akademik', currentPrestige, node.requiredPrestige),
        if (node.minCommercial > 0)
          _reqChip('Niaga', currentCommercial, node.minCommercial),
        if (node.minPedagogy > 0)
          _reqChip('Pedagogis', currentPedagogy, node.minPedagogy),
        if (node.minDiplomacy > 0)
          _reqChip('Diplomasi', currentDiplomacy, node.minDiplomacy),
      ];
      if (reqChips.isNotEmpty) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: reqChips,
            ),
          ),
        );
      }
    }

    if (aheadOfEra && !node.isUnlocked) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            'Riset Pelopor: +40% CIP sebelum tahun ${node.requiredYear}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFFF57C00),
            ),
          ),
        ),
      );
    }

    if (!node.isUnlocked && canUnlock && !canAfford) {
      widgets.add(
        const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: Text(
            'CIP belum cukup',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: _Palette.danger,
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  Widget _buildAction() {
    if (!node.isUnlocked) {
      final enabled = canUnlock && canAfford;
      return SizedBox(
        height: 36,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: themeColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor: _Palette.divider,
            disabledForegroundColor: _Palette.disabled,
            elevation: enabled ? 2 : 0,
            shadowColor: themeColor.withValues(alpha: 0.5),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          onPressed: enabled ? onUnlock : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  canUnlock ? 'SAHKAN KEBIJAKAN ($cost CIP)' : 'SYARAT BELUM TERPENUHI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 10.5,
                  ),
                ),
              ),
              Icon(
                canUnlock ? Icons.arrow_forward_rounded : Icons.lock_rounded,
                size: 16,
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _Palette.successSoft,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: _Palette.success.withValues(alpha: 0.25),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 14,
                  color: _Palette.success,
                ),
                SizedBox(width: 5),
                Text(
                  'BERLAKU',
                  style: TextStyle(
                    color: _Palette.success,
                    fontWeight: FontWeight.w900,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (node.canRevert) ...[
          const SizedBox(width: 6),
          SizedBox(
            height: 36,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _Palette.muted,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _Palette.divider,
                disabledForegroundColor: _Palette.disabled,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              onPressed: canRevert ? onRevert : null,
              icon: const Icon(Icons.replay_rounded, size: 14),
              label: Text(
                'Cabut (+$refund)',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DeltaBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _DeltaBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  final num culturalPoints;
  final double virality;
  final double viralityDelta;
  final double prestige;
  final double prestigeDelta;
  final double commercial;
  final double commercialDelta;
  final double pedagogy;
  final double pedagogyDelta;
  final double dominance;
  final double dominanceDelta;
  final double drift;
  final double driftDelta;
  final double threat;
  final double threatDelta;

  const _StatsBar({
    required this.culturalPoints,
    required this.virality,
    required this.viralityDelta,
    required this.prestige,
    required this.prestigeDelta,
    required this.commercial,
    required this.commercialDelta,
    required this.pedagogy,
    required this.pedagogyDelta,
    required this.dominance,
    required this.dominanceDelta,
    required this.drift,
    required this.driftDelta,
    required this.threat,
    required this.threatDelta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _Layout.bottomBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF14283B), _Palette.navy],
        ),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_Palette.navyLight, Color(0xFF16293D)],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _Palette.gold.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome,
                    color: Color(0xFFFFCA28), size: 14),
                const SizedBox(width: 5),
                Text(
                  '$culturalPoints CIP',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Daya Tarik',
              icon: Icons.movie_filter_rounded,
              currentValue: virality,
              deltaValue: viralityDelta,
              baseColor: const Color(0xFFEC407A),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Akademik',
              icon: Icons.science_rounded,
              currentValue: prestige,
              deltaValue: prestigeDelta,
              baseColor: const Color(0xFF29B6F6),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Niaga',
              icon: Icons.anchor_rounded,
              currentValue: commercial,
              deltaValue: commercialDelta,
              baseColor: const Color(0xFF26A69A),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Pedagogis',
              icon: Icons.school_rounded,
              currentValue: pedagogy,
              deltaValue: pedagogyDelta,
              baseColor: const Color(0xFF66BB6A),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Diplomasi',
              icon: Icons.gavel_rounded,
              currentValue: dominance,
              deltaValue: dominanceDelta,
              baseColor: const Color(0xFFFFB300),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Dialek Liar',
              icon: Icons.call_split_rounded,
              currentValue: drift,
              deltaValue: driftDelta,
              baseColor: const Color(0xFFAB47BC),
              invertGoodBad: true,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Gesekan',
              icon: Icons.public_off_rounded,
              currentValue: threat,
              deltaValue: threatDelta,
              baseColor: const Color(0xFFEF5350),
              invertGoodBad: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _TraitPreviewMeterBar extends StatelessWidget {
  final String label;
  final IconData icon;
  final double currentValue;
  final double deltaValue;
  final Color baseColor;
  final bool invertGoodBad;

  const _TraitPreviewMeterBar({
    required this.label,
    required this.icon,
    required this.currentValue,
    required this.deltaValue,
    required this.baseColor,
    this.invertGoodBad = false,
  });

  @override
  Widget build(BuildContext context) {
    final cur = currentValue.clamp(0.0, 1.0);
    final projected = (cur + deltaValue).clamp(0.0, 1.0);
    final deltaPct = (deltaValue * 100).round();

    String deltaLabel = '';
    Color deltaColor = Colors.white70;
    if (deltaPct != 0) {
      deltaLabel = deltaPct > 0 ? '+$deltaPct' : '$deltaPct';
      final isPositiveGood = invertGoodBad ? (deltaPct < 0) : (deltaPct > 0);
      deltaColor =
      isPositiveGood ? const Color(0xFF00E676) : const Color(0xFFFF5252);
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 10.5, color: baseColor),
                  const SizedBox(width: 2.5),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(cur * 100).round()}',
                  style: TextStyle(
                    color: baseColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (deltaLabel.isNotEmpty) ...[
                  const SizedBox(width: 2),
                  Text(
                    '($deltaLabel)',
                    style: TextStyle(
                      color: deltaColor,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 7,
          width: double.infinity,
          child: CustomPaint(
            painter: _PreviewBarPainter(
              current: cur,
              projected: projected,
              baseColor: baseColor,
              deltaColor: deltaColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewBarPainter extends CustomPainter {
  final double current;
  final double projected;
  final Color baseColor;
  final Color deltaColor;

  _PreviewBarPainter({
    required this.current,
    required this.projected,
    required this.baseColor,
    required this.deltaColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgRRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(4),
    );
    canvas.clipRRect(bgRRect);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = _Palette.navyTrack,
    );

    final curWidth = size.width * current;
    final projWidth = size.width * projected;

    Paint fillPaint(double width) => Paint()
      ..shader = LinearGradient(
        colors: [
          Color.lerp(baseColor, Colors.white, 0.28)!,
          baseColor,
        ],
      ).createShader(Rect.fromLTWH(0, 0, max(width, 1), size.height));

    if (projected >= current) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, curWidth, size.height),
        fillPaint(curWidth),
      );
      if (projWidth > curWidth) {
        canvas.drawRect(
          Rect.fromLTWH(curWidth, 0, projWidth - curWidth, size.height),
          Paint()..color = deltaColor,
        );
      }
    } else {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, projWidth, size.height),
        fillPaint(projWidth),
      );
      canvas.drawRect(
        Rect.fromLTWH(projWidth, 0, curWidth - projWidth, size.height),
        Paint()..color = deltaColor.withValues(alpha: 0.85),
      );
    }

    final tick = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    for (final f in const [0.25, 0.5, 0.75]) {
      final x = size.width * f;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), tick);
    }
  }

  @override
  bool shouldRepaint(covariant _PreviewBarPainter oldDelegate) =>
      oldDelegate.current != current ||
          oldDelegate.projected != projected ||
          oldDelegate.baseColor != baseColor ||
          oldDelegate.deltaColor != deltaColor;
}

class _HexagonNodeWidget extends StatefulWidget {
  final TechNode node;
  final IconData icon;
  final Color themeColor;
  final bool isSelected;
  final bool isUnlockable;
  final bool hasSynergy;

  const _HexagonNodeWidget({
    required this.node,
    required this.icon,
    required this.themeColor,
    required this.isSelected,
    required this.isUnlockable,
    this.hasSynergy = false,
  });

  @override
  State<_HexagonNodeWidget> createState() => _HexagonNodeWidgetState();
}

class _HexagonNodeWidgetState extends State<_HexagonNodeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  _NodeState get _state {
    if (widget.node.isUnlocked) return _NodeState.unlocked;
    if (widget.isUnlockable) return _NodeState.available;
    return _NodeState.locked;
  }

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _HexagonNodeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    if (_state == _NodeState.available) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      if (_pulse.isAnimating) _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final themeColor = widget.themeColor;

    final Color iconColor = switch (state) {
      _NodeState.unlocked => Colors.white,
      _NodeState.available => themeColor,
      _NodeState.locked => const Color(0xFF607D8B),
    };

    return AnimatedScale(
      scale: widget.isSelected ? 1.14 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: SizedBox(
        width: _Layout.hexSize,
        height: _Layout.hexSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HexNodePainter(
                  state: state,
                  themeColor: themeColor,
                  isSelected: widget.isSelected,
                  pulse: _pulse,
                ),
                child: Center(
                  child: Icon(widget.icon, size: 21, color: iconColor),
                ),
              ),
            ),
            if (widget.hasSynergy && !widget.node.isUnlocked)
              Positioned(
                left: -2,
                top: -2,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    color: _Palette.gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.4),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 3),
                    ],
                  ),
                  child: const Icon(
                    Icons.discount_rounded,
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            if (state != _NodeState.available)
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: state == _NodeState.unlocked
                          ? themeColor
                          : const Color(0xFF90A4AE),
                      width: 1.4,
                    ),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 3),
                    ],
                  ),
                  child: Icon(
                    state == _NodeState.unlocked
                        ? Icons.check_rounded
                        : Icons.lock_rounded,
                    size: 10,
                    color: state == _NodeState.unlocked
                        ? themeColor
                        : const Color(0xFF78909C),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HexNodePainter extends CustomPainter {
  final _NodeState state;
  final Color themeColor;
  final bool isSelected;
  final Animation<double> pulse;

  _HexNodePainter({
    required this.state,
    required this.themeColor,
    required this.isSelected,
    required this.pulse,
  }) : super(repaint: pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;
    final path = _hexPath(center, radius);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final t = Curves.easeInOut.transform(pulse.value);

    if (state == _NodeState.available) {
      canvas.drawPath(
        path,
        Paint()
          ..color = themeColor.withValues(alpha: 0.28 + 0.30 * t)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 + 6 * t),
      );
    }

    if (isSelected) {
      canvas.drawPath(
        path,
        Paint()
          ..color = _Palette.gold.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }

    canvas.drawShadow(path, Colors.black45, 5, false);

    final Color top;
    final Color bottom;
    switch (state) {
      case _NodeState.unlocked:
        top = Color.lerp(themeColor, Colors.white, 0.22)!;
        bottom = themeColor;
        break;
      case _NodeState.available:
        top = Colors.white;
        bottom = Color.lerp(Colors.white, themeColor, 0.16)!;
        break;
      case _NodeState.locked:
        top = const Color(0xFFECEFF1);
        bottom = const Color(0xFFCFD8DC);
        break;
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );

    final Color innerColor = switch (state) {
      _NodeState.unlocked => Colors.white.withValues(alpha: 0.45),
      _NodeState.available => themeColor.withValues(alpha: 0.25),
      _NodeState.locked => const Color(0xFF90A4AE).withValues(alpha: 0.4),
    };
    canvas.drawPath(
      _hexPath(center, radius - 5),
      Paint()
        ..color = innerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = isSelected
            ? _Palette.gold
            : (state == _NodeState.locked
            ? themeColor.withValues(alpha: 0.55)
            : themeColor)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = isSelected ? 3.5 : 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _HexNodePainter oldDelegate) =>
      oldDelegate.state != state ||
          oldDelegate.themeColor != themeColor ||
          oldDelegate.isSelected != isSelected;
}

class _ScenicBackgroundPainter extends CustomPainter {
  final TechCategory category;
  final List<TechNode> nodes;
  final Map<String, Offset> positions;
  final Color themeColor;

  _ScenicBackgroundPainter({
    required this.category,
    required this.nodes,
    required this.positions,
    required this.themeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _CategoryStyle.of(category).background,
        ).createShader(rect),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.7, -0.8),
          radius: 0.9,
          colors: [
            Colors.white.withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );

    _drawHoneycomb(canvas, size);

    final farPath = Path()
      ..moveTo(0, size.height * 0.62)
      ..lineTo(size.width * 0.10, size.height * 0.46)
      ..lineTo(size.width * 0.27, size.height * 0.60)
      ..lineTo(size.width * 0.46, size.height * 0.40)
      ..lineTo(size.width * 0.66, size.height * 0.58)
      ..lineTo(size.width * 0.86, size.height * 0.36)
      ..lineTo(size.width, size.height * 0.54)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      farPath,
      Paint()..color = Colors.white.withValues(alpha: 0.10),
    );

    final mtnPath = Path()
      ..moveTo(0, size.height * 0.75)
      ..lineTo(size.width * 0.18, size.height * 0.42)
      ..lineTo(size.width * 0.35, size.height * 0.68)
      ..lineTo(size.width * 0.55, size.height * 0.38)
      ..lineTo(size.width * 0.78, size.height * 0.72)
      ..lineTo(size.width, size.height * 0.50)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      mtnPath,
      Paint()
        ..color = category == TechCategory.linguistics
            ? const Color(0xFFA5D6A7).withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.15),
    );

    _drawConnections(canvas, size);
  }

  void _drawHoneycomb(Canvas canvas, Size size) {
    const double r = 26;
    final double w = sqrt(3) * r;
    final path = Path();

    int row = 0;
    for (double y = 0; y < size.height + r; y += r * 1.5, row++) {
      final double offsetX = row.isOdd ? w / 2 : 0;
      for (double x = -w + offsetX; x < size.width + w; x += w) {
        path.addPath(_hexPath(Offset(x, y), r), Offset.zero);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.13)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _drawConnections(Canvas canvas, Size size) {
    final leftAreaWidth = size.width * (1 - _Layout.graphRightFactor);
    final availHeight = size.height - _Layout.specimenReserve;

    final unlocked = {
      for (final n in nodes)
        if (n.isUnlocked) n.id,
    };

    final inactivePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final openPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final activeGlow = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;
    final activeCore = Paint()
      ..color = themeColor
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;

    for (final node in nodes) {
      final p1Rel = positions[node.id];
      if (p1Rel == null) continue;
      final p1 = Offset(p1Rel.dx * leftAreaWidth, p1Rel.dy * availHeight);

      for (final reqId in node.prerequisites) {
        final p2Rel = positions[reqId];
        if (p2Rel == null) continue;
        final p2 = Offset(p2Rel.dx * leftAreaWidth, p2Rel.dy * availHeight);

        final reqUnlocked = unlocked.contains(reqId);
        if (reqUnlocked && node.isUnlocked) {
          canvas.drawLine(p1, p2, activeGlow);
          canvas.drawLine(p1, p2, activeCore);
        } else if (reqUnlocked) {
          canvas.drawLine(p1, p2, openPaint);
        } else {
          _drawDashedLine(canvas, p1, p2, inactivePaint);
        }
      }
    }
  }

  void _drawDashedLine(
      Canvas canvas,
      Offset a,
      Offset b,
      Paint paint, {
        double dash = 7,
        double gap = 6,
      }) {
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;

    double d = 0;
    while (d < total) {
      final start = a + dir * d;
      final end = a + dir * min(d + dash, total);
      canvas.drawLine(start, end, paint);
      d += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _ScenicBackgroundPainter oldDelegate) => true;
}