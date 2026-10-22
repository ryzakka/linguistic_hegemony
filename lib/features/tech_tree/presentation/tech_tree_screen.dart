import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../simulation/presentation/game_controller.dart';
import '../domain/tech_node.dart';
import 'tech_tree_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  KONSTANTA TAMPILAN
// ─────────────────────────────────────────────────────────────────────────────

/// Ukuran & proporsi tata letak. Nilai-nilai ini saling terkait
/// (kanvas simpul, painter latar, dan kartu detail), jadi dipusatkan di sini.
class _Layout {
  const _Layout._();

  static const double tabBarHeight = 46;
  static const double bottomBarHeight = 54;

  /// Ruang di bawah kanvas yang dipakai kotak "Spesimen Kalimat Hidup".
  static const double specimenReserve = 42;

  /// Lebar area kanvas simpul = 1 - graphRightFactor (dari lebar layar).
  static const double graphRightFactor = 0.36;
  static const double specimenRightFactor = 0.37;
  static const double detailWidthFactor = 0.34;

  static const double hexSize = 56;

  /// Lebar kolom satu simpul (heksagon + label di bawahnya).
  static const double labelWidth = 80;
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

/// Identitas visual tiap kategori (nama tab, ikon, warna tema, warna latar).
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
    title: 'Linguistik',
    icon: Icons.translate_rounded,
    color: Color(0xFF43A047),
    background: [Color(0xFF81D4FA), Color(0xFFE1F5FE)],
  );
  static const vectors = _CategoryStyle(
    title: 'Media & Vektor',
    icon: Icons.podcasts_rounded,
    color: Color(0xFF0288D1),
    background: [Color(0xFF4FC3F7), Color(0xFF0288D1)],
  );
  static const institutional = _CategoryStyle(
    title: 'Institusi Global',
    icon: Icons.account_balance_rounded,
    color: Color(0xFF5C6BC0),
    background: [Color(0xFF9FA8DA), Color(0xFFE8EAF6)],
  );
  static const sociocultural = _CategoryStyle(
    title: 'Sosiokultural',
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

/// "+12" / "-5" / "0"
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

// ─────────────────────────────────────────────────────────────────────────────
//  LAYAR UTAMA
// ─────────────────────────────────────────────────────────────────────────────

class TechTreeScreen extends ConsumerStatefulWidget {
  const TechTreeScreen({super.key});

  @override
  ConsumerState<TechTreeScreen> createState() => _TechTreeScreenState();
}

class _TechTreeScreenState extends ConsumerState<TechTreeScreen>
    with SingleTickerProviderStateMixin {
  TechCategory _selectedTab = TechCategory.linguistics;
  String? _selectedNodeId;

  /// Satu pewaktu pelan untuk awan dan aliran energi di jalur koneksi.
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  // Tata letak sarang lebah 8 heksagon per tab (x: 0..1, y: 0..1)
  static const Map<String, Offset> _hexPositions = {
    // Tab 1: Linguistik (8)
    'ling_phonetic_script': Offset(0.14, 0.50),
    'ling_slang_flexibility': Offset(0.30, 0.25),
    'ling_genderless': Offset(0.30, 0.75),
    'ling_svo_syntax': Offset(0.48, 0.20),
    'ling_analytic_verbs': Offset(0.48, 0.80),
    'ling_loanword_sponge': Offset(0.64, 0.36),
    'ling_braille_sign': Offset(0.64, 0.68),
    'ling_universal_grammar': Offset(0.84, 0.50),

    // Tab 2: Vektor Budaya (8)
    'vec_short_video_memes': Offset(0.14, 0.50),
    'vec_fansub_network': Offset(0.30, 0.26),
    'vec_music_streaming': Offset(0.30, 0.74),
    'vec_webnovel_comics': Offset(0.48, 0.22),
    'vec_global_pop_wave': Offset(0.48, 0.76),
    'vec_esports_metaverse': Offset(0.66, 0.34),
    'vec_literary_nobel': Offset(0.66, 0.70),
    'vec_dubbing_monopoly': Offset(0.84, 0.50),

    // Tab 3: Institusi Global (8)
    'inst_diaspora_hubs': Offset(0.14, 0.50),
    'inst_trade_contracts': Offset(0.30, 0.26),
    'inst_academic_journals': Offset(0.30, 0.74),
    'inst_aviation_protocol': Offset(0.48, 0.22),
    'inst_code_llm_corpus': Offset(0.48, 0.78),
    'inst_central_bank': Offset(0.66, 0.42),
    'inst_school_mandate': Offset(0.68, 0.74),
    'inst_un_treaty': Offset(0.85, 0.50),

    // Tab 4: Sosiokultural (8)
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
    'ling_phonetic_script': Icons.spellcheck_rounded,
    'ling_slang_flexibility': Icons.forum_rounded,
    'ling_genderless': Icons.wc_rounded,
    'ling_svo_syntax': Icons.compare_arrows_rounded,
    'ling_analytic_verbs': Icons.schedule_rounded,
    'ling_loanword_sponge': Icons.extension_rounded,
    'ling_braille_sign': Icons.pan_tool_rounded,
    'ling_universal_grammar': Icons.architecture_rounded,
    'vec_short_video_memes': Icons.slow_motion_video_rounded,
    'vec_fansub_network': Icons.vpn_key_rounded,
    'vec_music_streaming': Icons.headphones_rounded,
    'vec_webnovel_comics': Icons.auto_stories_rounded,
    'vec_global_pop_wave': Icons.movie_filter_rounded,
    'vec_esports_metaverse': Icons.sports_esports_rounded,
    'vec_literary_nobel': Icons.workspace_premium_rounded,
    'vec_dubbing_monopoly': Icons.child_care_rounded,
    'inst_diaspora_hubs': Icons.flight_takeoff_rounded,
    'inst_trade_contracts': Icons.directions_boat_rounded,
    'inst_academic_journals': Icons.menu_book_rounded,
    'inst_aviation_protocol': Icons.radar_rounded,
    'inst_code_llm_corpus': Icons.terminal_rounded,
    'inst_central_bank': Icons.account_balance_wallet_rounded,
    'inst_school_mandate': Icons.school_rounded,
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

    // Progres per kategori untuk lencana di tab.
    final progress = <TechCategory, (int, int)>{
      for (final c in _CategoryStyle.order)
        c: (
        techNodes.where((n) => n.category == c && n.isUnlocked).length,
        techNodes.where((n) => n.category == c).length,
        ),
    };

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

    // Hitung Delta Preview (Jika node belum dibuka -> efek positif; jika sudah dibuka -> efek saat di-Revert!)
    final double sign = selectedNode.isUnlocked ? -1.0 : 1.0;
    final double previewViralityDelta =
        (selectedNode.viralityPoints * sign) / 100.0;
    final double previewPrestigeDelta =
        (selectedNode.prestigeBoost * sign) / 100.0;
    final double previewDominanceDelta =
        (selectedNode.dominancePoints * sign) / 100.0;
    final double previewDriftDelta = (selectedNode.driftDelta * sign) / 100.0;

    final style = _CategoryStyle.of(_selectedTab);
    final Color themeColor = style.color;
    final media = MediaQuery.of(context);
    final double screenWidth = media.size.width - media.padding.horizontal;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. TOP NAVIGATION 4 TABS
            _TopBar(
              selected: _selectedTab,
              progress: progress,
              onSelect: _selectTab,
              onClose: () => Navigator.of(context).pop(),
            ),

            // 2. KANVAS HEKSAGON, SPESIMEN KALIMAT HIDUP & KARTU INSPEKSI
            Expanded(
              child: Stack(
                children: [
                  // Lapisan statis (langit, sarang lebah, perbukitan) — digambar sekali.
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _SceneryPainter(
                          category: _selectedTab,
                          themeColor: themeColor,
                        ),
                      ),
                    ),
                  ),

                  // Lapisan bergerak (awan tipis + jalur koneksi dengan aliran energi).
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _FlowPainter(
                          ambient: _ambient,
                          nodes: categoryNodes,
                          positions: _hexPositions,
                          themeColor: themeColor,
                        ),
                      ),
                    ),
                  ),

                  // Jaringan 8 Simpul Heksagon di Kiri
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: _Layout.specimenReserve,
                    right: screenWidth * _Layout.graphRightFactor,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            for (int i = 0; i < categoryNodes.length; i++)
                              _buildNode(
                                categoryNodes[i],
                                i,
                                constraints,
                                selectedNode,
                                themeColor,
                                    (n) => techController.canUnlockNode(
                                  n,
                                  gameState.globalPrestige,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),

                  // Kotak "Spesimen Kalimat Hidup" (Live Linguistic Specimen) di Kiri Bawah
                  Positioned(
                    left: 12,
                    bottom: 8,
                    right: screenWidth * _Layout.specimenRightFactor,
                    child: _SpecimenBar(
                      title: 'Spesimen ${gameState.languageName}',
                      text: '${gameState.generateLiveSpecimen(unlockedIds)}',
                      themeColor: themeColor,
                    ),
                  ),

                  // Kartu Detail Putih di Sisi Kanan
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

            // 3. BILAH BAWAH DENGAN GARIS VISUAL PREDIKSI (PREVIEW DELTA BAR)
            _StatsBar(
              culturalPoints: gameState.culturalPoints,
              virality: gameState.globalVirality / 100.0,
              viralityDelta: previewViralityDelta,
              prestige: gameState.globalPrestige / 100.0,
              prestigeDelta: previewPrestigeDelta,
              dominance: gameState.globalDominance / 100.0,
              dominanceDelta: previewDominanceDelta,
              drift: gameState.globalDriftRisk / 100.0,
              driftDelta: previewDriftDelta,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNode(
      TechNode node,
      int index,
      BoxConstraints constraints,
      TechNode selectedNode,
      Color themeColor,
      bool Function(TechNode) isUnlockable,
      ) {
    final rel = _hexPositions[node.id] ?? const Offset(0.5, 0.5);
    final dx = rel.dx * constraints.maxWidth;
    final dy = rel.dy * constraints.maxHeight;

    return Positioned(
      key: ValueKey('${_selectedTab.name}-${node.id}'),
      left: dx - _Layout.labelWidth / 2,
      top: dy - _Layout.hexSize / 2,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        // Simpul muncul berurutan saat berpindah tab (satu momen, bukan gerak terus-menerus).
        duration: Duration(milliseconds: 320 + index * 55),
        curve: Curves.easeOutBack,
        builder: (context, v, child) => Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _selectedNodeId = node.id),
          child: _HexagonNodeWidget(
            node: node,
            icon: _nodeIcons[node.id] ?? Icons.auto_awesome_rounded,
            themeColor: themeColor,
            isSelected: node.id == selectedNode.id,
            isUnlockable: isUnlockable(node),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BAR ATAS (TAB KATEGORI)
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final TechCategory selected;
  final Map<TechCategory, (int, int)> progress;
  final ValueChanged<TechCategory> onSelect;
  final VoidCallback onClose;

  const _TopBar({
    required this.selected,
    required this.progress,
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
          // Penyeimbang agar tab tetap di tengah.
          const SizedBox(width: 32),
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
                        unlocked: progress[_CategoryStyle.order[i]]?.$1 ?? 0,
                        total: progress[_CategoryStyle.order[i]]?.$2 ?? 0,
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
  final int unlocked;
  final int total;
  final VoidCallback onTap;

  const _TopTabButton({
    required this.style,
    required this.isSelected,
    required this.unlocked,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = style.color;
    final complete = total > 0 && unlocked >= total;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.55) : Colors.transparent,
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
            const SizedBox(width: 6),
            // Progres simpul yang sudah aktif di kategori ini.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: complete
                    ? color
                    : (isSelected
                    ? color.withValues(alpha: 0.16)
                    : _Palette.divider),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$unlocked/$total',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: complete
                      ? Colors.white
                      : (isSelected ? color : _Palette.muted),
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
//  KOTAK SPESIMEN KALIMAT HIDUP
// ─────────────────────────────────────────────────────────────────────────────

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
        color: Colors.white.withValues(alpha: 0.94),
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
            // Kalimat baru muncul dengan pudar halus saat simpul dibuka/dicabut.
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.centerLeft,
                children: [...previous, if (current != null) current],
              ),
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
                key: ValueKey(text),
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
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  KARTU DETAIL NODE
// ─────────────────────────────────────────────────────────────────────────────

class _NodeDetailCard extends StatelessWidget {
  final TechNode node;
  final IconData icon;
  final Color themeColor;
  final String categoryLabel;
  final num currentPrestige;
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
        child: Stack(
          children: [
            // Ikon besar samar sebagai penanda identitas simpul.
            Positioned(
              right: -16,
              bottom: 40,
              child: Icon(
                icon,
                size: 96,
                color: themeColor.withValues(alpha: 0.06),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Garis aksen berwarna tema di bagian atas kartu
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
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 8),
                        Expanded(child: _buildBody()),
                        const Divider(height: 12, color: _Palette.divider),
                        ..._buildRequirement(),
                        _buildAction(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Header: ikon, judul, kategori & status ──────────────────────────────
  Widget _buildHeader() {
    final String statusText;
    final Color statusColor;
    if (node.isUnlocked) {
      statusText = 'AKTIF';
      statusColor = _Palette.success;
    } else if (canUnlock) {
      statusText = 'TERSEDIA';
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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                themeColor.withValues(alpha: 0.20),
                themeColor.withValues(alpha: 0.08),
              ],
            ),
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
                  fontSize: 13.5,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                  color: _Palette.ink,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      categoryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: _Palette.disabled,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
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

  // ── Deskripsi + badge dampak parameter ──────────────────────────────────
  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            node.description,
            style: const TextStyle(
              fontSize: 11,
              height: 1.45,
              color: _Palette.slate,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            node.isUnlocked
                ? 'Dampak yang hilang jika dicabut'
                : 'Dampak jika dikembangkan',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              color: _Palette.muted,
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              if (node.viralityPoints != 0)
                _DeltaBadge(
                  label: 'Daya Tular ${_signed(node.viralityPoints)}',
                  color: const Color(0xFFE91E63),
                  up: node.viralityPoints > 0,
                ),
              if (node.prestigeBoost != 0)
                _DeltaBadge(
                  label: 'Prestise ${_signed(node.prestigeBoost)}',
                  color: const Color(0xFF0288D1),
                  up: node.prestigeBoost > 0,
                ),
              if (node.dominancePoints != 0)
                _DeltaBadge(
                  label: 'Dominasi ${_signed(node.dominancePoints)}',
                  color: const Color(0xFFF57C00),
                  up: node.dominancePoints > 0,
                ),
              if (node.driftDelta != 0)
                _DeltaBadge(
                  label: 'Risiko Kreol ${_signed(node.driftDelta)}',
                  color: node.driftDelta > 0
                      ? const Color(0xFF8E24AA)
                      : const Color(0xFF43A047),
                  up: node.driftDelta > 0,
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Syarat prestise & petunjuk CIP ──────────────────────────────────────
  List<Widget> _buildRequirement() {
    final widgets = <Widget>[];

    if (node.requiredPrestige > 0 && !node.isUnlocked) {
      final met = currentPrestige >= node.requiredPrestige;
      final color = met ? _Palette.success : _Palette.danger;
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                met ? Icons.check_circle_rounded : Icons.lock_clock_rounded,
                size: 12,
                color: color,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'Syarat Prestise: ${node.requiredPrestige.round()} (Saat ini: ${currentPrestige.toStringAsFixed(0)})',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!node.isUnlocked && canUnlock && !canAfford) {
      widgets.add(
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Text(
            'CIP belum cukup',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: _Palette.danger,
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  // ── Tombol aksi: Kembangkan / Aktif + Cabut ─────────────────────────────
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
                  canUnlock ? 'Kembangkan · $cost CIP' : 'Terkunci',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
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
                  'Aktif',
                  style: TextStyle(
                    color: _Palette.success,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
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
  final bool up;

  const _DeltaBadge({
    required this.label,
    required this.color,
    required this.up,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 3, 7, 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BILAH BAWAH (CIP + 4 METER DENGAN PRATINJAU DELTA)
// ─────────────────────────────────────────────────────────────────────────────

class _StatsBar extends StatelessWidget {
  final num culturalPoints;
  final double virality;
  final double viralityDelta;
  final double prestige;
  final double prestigeDelta;
  final double dominance;
  final double dominanceDelta;
  final double drift;
  final double driftDelta;

  const _StatsBar({
    required this.culturalPoints,
    required this.virality,
    required this.viralityDelta,
    required this.prestige,
    required this.prestigeDelta,
    required this.dominance,
    required this.dominanceDelta,
    required this.drift,
    required this.driftDelta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _Layout.bottomBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF14283B), _Palette.navy],
        ),
        border: Border(
          top: BorderSide(color: Color(0x1FFFFFFF), width: 1),
        ),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Row(
        children: [
          // Chip CIP
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_Palette.navyLight, Color(0xFF16293D)],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _Palette.gold.withValues(alpha: 0.55),
              ),
              boxShadow: [
                BoxShadow(
                  color: _Palette.gold.withValues(alpha: 0.12),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFFFFCA28), size: 15),
                const SizedBox(width: 6),
                const Text(
                  'CIP',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$culturalPoints',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Bar 1: Daya Tular + Garis Prediksi
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Daya Tular',
              icon: Icons.local_fire_department_rounded,
              currentValue: virality,
              deltaValue: viralityDelta,
              baseColor: const Color(0xFFEC407A),
            ),
          ),
          const SizedBox(width: 14),

          // Bar 2: Prestise + Garis Prediksi
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Prestise & Baku',
              icon: Icons.workspace_premium_rounded,
              currentValue: prestige,
              deltaValue: prestigeDelta,
              baseColor: const Color(0xFF29B6F6),
            ),
          ),
          const SizedBox(width: 14),

          // Bar 3: Dominasi Asimilasi + Garis Prediksi
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Dominasi L1',
              icon: Icons.flag_rounded,
              currentValue: dominance,
              deltaValue: dominanceDelta,
              baseColor: const Color(0xFFFFB300),
            ),
          ),
          const SizedBox(width: 14),

          // Bar 4: Risiko Kreol + Garis Prediksi
          Expanded(
            child: _TraitPreviewMeterBar(
              label: 'Risiko Kreol',
              icon: Icons.warning_amber_rounded,
              currentValue: drift,
              deltaValue: driftDelta,
              baseColor: const Color(0xFFAB47BC),
              invertGoodBad: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget Bar dengan Garis Visual Prediksi Pertambahan/Pengurangan (Preview Delta Bar)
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
                  Icon(icon, size: 11, color: baseColor),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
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
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (deltaLabel.isNotEmpty) ...[
                  const SizedBox(width: 3),
                  Text(
                    '($deltaLabel)',
                    style: TextStyle(
                      color: deltaColor,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 8,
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

    // 1. Latar Belakang Bar
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = _Palette.navyTrack,
    );

    final curWidth = size.width * current;
    final projWidth = size.width * projected;

    // Isi bar utama dengan gradasi tipis agar terasa lebih "hidup"
    Paint fillPaint(double width) => Paint()
      ..shader = LinearGradient(
        colors: [
          Color.lerp(baseColor, Colors.white, 0.28)!,
          baseColor,
        ],
      ).createShader(Rect.fromLTWH(0, 0, max(width, 1), size.height));

    if (projected >= current) {
      // Pertambahan: Gambar nilai saat ini dulu, lalu segmen prediksi di ujung kanannya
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
      // Pengurangan: Gambar nilai proyeksi dulu, lalu segmen yang akan hilang dengan warna pengurangan
      canvas.drawRect(
        Rect.fromLTWH(0, 0, projWidth, size.height),
        fillPaint(projWidth),
      );
      canvas.drawRect(
        Rect.fromLTWH(projWidth, 0, curWidth - projWidth, size.height),
        Paint()..color = deltaColor.withValues(alpha: 0.85),
      );
    }

    // Penanda skala 25 / 50 / 75 %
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

// ─────────────────────────────────────────────────────────────────────────────
//  SIMPUL HEKSAGON
// ─────────────────────────────────────────────────────────────────────────────

class _HexagonNodeWidget extends StatefulWidget {
  final TechNode node;
  final IconData icon;
  final Color themeColor;
  final bool isSelected;
  final bool isUnlockable;

  const _HexagonNodeWidget({
    required this.node,
    required this.icon,
    required this.themeColor,
    required this.isSelected,
    required this.isUnlockable,
  });

  @override
  State<_HexagonNodeWidget> createState() => _HexagonNodeWidgetState();
}

class _HexagonNodeWidgetState extends State<_HexagonNodeWidget>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  /// Cincin + percikan sesaat ketika simpul baru saja dikembangkan.
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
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
    if (!oldWidget.node.isUnlocked && widget.node.isUnlocked) {
      _burst.forward(from: 0);
    }
    _syncPulse();
  }

  /// Simpul yang siap dikembangkan berdenyut halus sebagai petunjuk.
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
    _burst.dispose();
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

    return SizedBox(
      width: _Layout.labelWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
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
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _BurstPainter(_burst, themeColor),
                      ),
                    ),
                  ),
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
          ),
          const SizedBox(height: 5),
          // Nama simpul selalu terbaca tanpa harus mengetuk.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: state == _NodeState.locked ? 0.62 : 0.88,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.node.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 8.5,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: switch (state) {
                  _NodeState.unlocked =>
                      Color.lerp(themeColor, _Palette.ink, 0.35),
                  _NodeState.available => _Palette.ink,
                  _NodeState.locked => _Palette.muted,
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cincin yang melebar + enam percikan, hanya tampil saat animasi berjalan.
class _BurstPainter extends CustomPainter {
  final Animation<double> t;
  final Color color;

  _BurstPainter(this.t, this.color) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final raw = t.value;
    if (raw <= 0 || raw >= 1) return;
    final v = Curves.easeOut.transform(raw);
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 * (0.9 + 1.2 * v);

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = color.withValues(alpha: (1 - v) * 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5 * (1 - v) + 0.5,
    );

    final spark = Paint()..color = _Palette.gold.withValues(alpha: 1 - v);
    for (int i = 0; i < 6; i++) {
      final a = i * pi / 3 + pi / 6;
      final p = center + Offset(cos(a), sin(a)) * (r * 1.1);
      canvas.drawCircle(p, 2.6 * (1 - v) + 0.4, spark);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.color != color;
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

    // Cahaya denyut untuk simpul yang siap dikembangkan
    if (state == _NodeState.available) {
      canvas.drawPath(
        path,
        Paint()
          ..color = themeColor.withValues(alpha: 0.28 + 0.30 * t)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 + 6 * t),
      );
    }

    // Cahaya emas untuk simpul terpilih
    if (isSelected) {
      canvas.drawPath(
        path,
        Paint()
          ..color = _Palette.gold.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }

    canvas.drawShadow(path, Colors.black45, 5, false);

    // Isi dengan gradasi vertikal
    final Color top;
    final Color bottom;
    switch (state) {
      case _NodeState.unlocked:
        top = Color.lerp(themeColor, Colors.white, 0.22)!;
        bottom = themeColor;
      case _NodeState.available:
        top = Colors.white;
        bottom = Color.lerp(Colors.white, themeColor, 0.16)!;
      case _NodeState.locked:
        top = const Color(0xFFECEFF1);
        bottom = const Color(0xFFCFD8DC);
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

    // Kilau tipis di separuh atas pada simpul aktif
    if (state == _NodeState.unlocked) {
      canvas.save();
      canvas.clipPath(path);
      canvas.drawRect(
        Rect.fromLTWH(rect.left, rect.top, rect.width, rect.height * 0.45),
        Paint()..color = Colors.white.withValues(alpha: 0.14),
      );
      canvas.restore();
    }

    // Cincin dalam tipis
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

    // Garis tepi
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

// ─────────────────────────────────────────────────────────────────────────────
//  LATAR PEMANDANGAN (STATIS)
// ─────────────────────────────────────────────────────────────────────────────

class _SceneryPainter extends CustomPainter {
  final TechCategory category;
  final Color themeColor;

  const _SceneryPainter({required this.category, required this.themeColor});

  /// Punggungan bukit halus dari titik-titik relatif (0..1).
  Path _ridge(Size s, List<Offset> pts) {
    final p = [for (final o in pts) Offset(o.dx * s.width, o.dy * s.height)];
    final path = Path()
      ..moveTo(0, s.height)
      ..lineTo(p.first.dx, p.first.dy);
    for (int i = 0; i < p.length - 1; i++) {
      final mid = (p[i] + p[i + 1]) / 2;
      path.quadraticBezierTo(p[i].dx, p[i].dy, mid.dx, mid.dy);
    }
    path
      ..lineTo(p.last.dx, p.last.dy)
      ..lineTo(s.width, s.height)
      ..close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Langit gradasi
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _CategoryStyle.of(category).background,
        ).createShader(rect),
    );

    // 2. Cahaya lembut di kanan atas + cakram terang kecil
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.7, -0.8),
          radius: 0.9,
          colors: [
            Colors.white.withValues(alpha: 0.42),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.10),
      size.height * 0.05,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    // 3. Pola sarang lebah samar
    _drawHoneycomb(canvas, size);

    // 4. Perbukitan berlapis (jauh → dekat)
    canvas.drawPath(
      _ridge(size, const [
        Offset(0, 0.62),
        Offset(0.12, 0.46),
        Offset(0.28, 0.60),
        Offset(0.46, 0.42),
        Offset(0.66, 0.58),
        Offset(0.86, 0.38),
        Offset(1, 0.54),
      ]),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );

    final midRect = Rect.fromLTWH(0, size.height * 0.4, size.width, size.height * 0.6);
    canvas.drawPath(
      _ridge(size, const [
        Offset(0, 0.78),
        Offset(0.18, 0.50),
        Offset(0.36, 0.72),
        Offset(0.56, 0.46),
        Offset(0.78, 0.74),
        Offset(1, 0.56),
      ]),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(themeColor, Colors.white, 0.45)!.withValues(alpha: 0.55),
            themeColor.withValues(alpha: 0.28),
          ],
        ).createShader(midRect),
    );

    canvas.drawPath(
      _ridge(size, const [
        Offset(0, 0.92),
        Offset(0.25, 0.85),
        Offset(0.5, 0.93),
        Offset(0.78, 0.86),
        Offset(1, 0.92),
      ]),
      Paint()..color = themeColor.withValues(alpha: 0.22),
    );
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
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _SceneryPainter old) =>
      old.category != category || old.themeColor != themeColor;
}

// ─────────────────────────────────────────────────────────────────────────────
//  LAPISAN BERGERAK: AWAN TIPIS + JALUR KONEKSI BERALIRAN
// ─────────────────────────────────────────────────────────────────────────────

class _FlowPainter extends CustomPainter {
  final Animation<double> ambient;
  final List<TechNode> nodes;
  final Map<String, Offset> positions;
  final Color themeColor;

  _FlowPainter({
    required this.ambient,
    required this.nodes,
    required this.positions,
    required this.themeColor,
  }) : super(repaint: ambient);

  @override
  void paint(Canvas canvas, Size size) {
    final t = ambient.value;
    _drawClouds(canvas, size, t);
    _drawConnections(canvas, size, t);
  }

  // Awan: kelipatan bulat dari t agar putarannya tanpa lompatan.
  void _drawClouds(Canvas canvas, Size size, double t) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.30);
    const speeds = [1, 2, 1, 2];
    for (int i = 0; i < 4; i++) {
      final f = (i * 0.27 + t * speeds[i]) % 1.0;
      final x = f * size.width * 1.3 - size.width * 0.15;
      final y = size.height * (0.10 + 0.09 * i);
      final s = size.height * (0.055 + 0.01 * (i % 2));
      canvas.drawCircle(Offset(x - s * 0.6, y), s * 0.45, p);
      canvas.drawCircle(Offset(x, y - s * 0.3), s * 0.6, p);
      canvas.drawCircle(Offset(x + s * 0.6, y), s * 0.45, p);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y + s * 0.1),
            width: s * 1.9,
            height: s * 0.7,
          ),
          Radius.circular(s * 0.35),
        ),
        p,
      );
    }
  }

  /// Kurva lembut dari prasyarat ke simpul tujuan (arah kiri → kanan).
  Path _link(Offset from, Offset to) {
    final half = (to.dx - from.dx) * 0.5;
    return Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(from.dx + half, from.dy, to.dx - half, to.dy, to.dx, to.dy);
  }

  Path _dashed(Path src, {double dash = 7, double gap = 6}) {
    final out = Path();
    for (final m in src.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        out.addPath(m.extractPath(d, min(d + dash, m.length)), Offset.zero);
        d += dash + gap;
      }
    }
    return out;
  }

  /// Titik-titik cahaya yang mengalir sepanjang jalur dari prasyarat ke tujuan.
  void _drawFlow(
      Canvas canvas,
      Path path,
      double t,
      Color glow, {
        int count = 2,
        double radius = 3.2,
      }) {
    for (final m in path.computeMetrics()) {
      for (int k = 0; k < count; k++) {
        final f = (t * 4 + k / count) % 1.0;
        final tan = m.getTangentForOffset(m.length * f);
        if (tan == null) continue;
        final a = sin(pi * f);
        canvas.drawCircle(
          tan.position,
          radius + 3,
          Paint()
            ..color = glow.withValues(alpha: 0.35 * a)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawCircle(
          tan.position,
          radius,
          Paint()..color = Colors.white.withValues(alpha: 0.95 * a),
        );
      }
    }
  }

  void _drawConnections(Canvas canvas, Size size, double t) {
    // Area kanvas simpul (selaras dengan Positioned di layar utama)
    final leftAreaWidth = size.width * (1 - _Layout.graphRightFactor);
    final availHeight = size.height - _Layout.specimenReserve;

    final unlocked = {
      for (final n in nodes)
        if (n.isUnlocked) n.id,
    };

    // Jalur tidak aktif (putus-putus, redup)
    final inactivePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    // Jalur terbuka: prasyarat sudah aktif, simpul tujuan belum
    final openPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Jalur aktif penuh: kedua ujung sudah aktif
    final activeGlow = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;
    final activeCore = Paint()
      ..color = themeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;

    for (final node in nodes) {
      final p1Rel = positions[node.id];
      if (p1Rel == null) continue;
      final to = Offset(p1Rel.dx * leftAreaWidth, p1Rel.dy * availHeight);

      for (final reqId in node.prerequisites) {
        final p2Rel = positions[reqId];
        if (p2Rel == null) continue;
        final from = Offset(p2Rel.dx * leftAreaWidth, p2Rel.dy * availHeight);

        final path = _link(from, to);
        final reqUnlocked = unlocked.contains(reqId);

        if (reqUnlocked && node.isUnlocked) {
          canvas.drawPath(path, activeGlow);
          canvas.drawPath(path, activeCore);
          _drawFlow(canvas, path, t, themeColor, count: 2);
        } else if (reqUnlocked) {
          canvas.drawPath(path, openPaint);
          _drawFlow(canvas, path, t, Colors.white, count: 1, radius: 2.6);
        } else {
          canvas.drawPath(_dashed(path), inactivePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FlowPainter old) =>
      old.nodes != nodes ||
          old.themeColor != themeColor ||
          old.positions != positions;
}