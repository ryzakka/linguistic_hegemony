import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../domain/country.dart';
import '../domain/game_state.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  PALET & FORMAT
// ─────────────────────────────────────────────────────────────────────────────

class _Palette {
  const _Palette._();

  static const Color ink = Color(0xFF1E293B);
  static const Color slate = Color(0xFF475569);
  static const Color muted = Color(0xFF64748B);
  static const Color faint = Color(0xFF94A3B8);
  static const Color line = Color(0xFFE2E8F0);
  static const Color surface = Color(0xFFF1F5F9);

  static const Color player = Color(0xFF43A047);
  static const Color playerDeep = Color(0xFF1B5E20);
  static const Color playerText = Color(0xFF2E7D32);
  static const Color playerFill = Color(0xFFE8F5E9);

  static const Color gold = Color(0xFFFFB300);
  static const Color silver = Color(0xFF90A4AE);
  static const Color bronze = Color(0xFFBF7B4A);
  static const Color neutralRank = Color(0xFFCBD5E1);
  static const Color neutralRankText = Color(0xFF334155);
}

final NumberFormat _compactFmt = NumberFormat.compact();

String _pct(double v) => '${(v * 100).toStringAsFixed(1)}%';

/// Warna blok bahasa; selaras dengan pewarnaan mode "Blok Regional" di peta.
Color _blocColor(LinguaFrancaBloc bloc) {
  switch (bloc) {
    case LinguaFrancaBloc.anglophone:
      return const Color(0xFF29B6F6);
    case LinguaFrancaBloc.sinophone:
      return const Color(0xFFEF5350);
    case LinguaFrancaBloc.hispanophone:
      return const Color(0xFFFFB300);
    case LinguaFrancaBloc.francophone:
      return const Color(0xFF5C6BC0);
    case LinguaFrancaBloc.arabophone:
      return const Color(0xFF26A69A);
    case LinguaFrancaBloc.russophone:
      return const Color(0xFFAB47BC);
    case LinguaFrancaBloc.indigenous:
      return const Color(0xFF66BB6A);
  }
}

/// Satu entri peringkat yang sudah siap tampil.
class _Entry {
  final int rank;
  final String name;
  final int value;
  final double ratio;
  final bool isPlayer;
  final Color color;
  final String? trend;

  const _Entry({
    required this.rank,
    required this.name,
    required this.value,
    required this.ratio,
    required this.isPlayer,
    required this.color,
    this.trend,
  });
}

/// Mengecilkan isi otomatis bila ruang kurang, tanpa overflow/gulir.
class _FitLeft extends StatelessWidget {
  final Widget child;

  const _FitLeft({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(width: c.maxWidth, child: child),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  DIALOG — HUD satu layar, tanpa gulir
// ─────────────────────────────────────────────────────────────────────────────

class LanguageLeaderboardDialog extends StatefulWidget {
  final GameState gameState;

  const LanguageLeaderboardDialog({super.key, required this.gameState});

  @override
  State<LanguageLeaderboardDialog> createState() =>
      _LanguageLeaderboardDialogState();
}

class _LanguageLeaderboardDialogState extends State<LanguageLeaderboardDialog> {
  int _tab = 0; // mode potret: 0 Peringkat, 1 Grafik

  List<_Entry> _buildEntries(GameState gameState) {
    final totalPop = gameState.totalGlobalPopulation;
    final rivals = gameState.rivals;

    final playerKey = '${gameState.languageName} (Bahasa Anda)';
    // Fasih + asli, sama dengan syarat kemenangan dan dengan cara bahasa
    // pesaing dihitung (fraksi warga yang fasih).
    final Map<String, int> standings = {
      playerKey: gameState.totalFluentAndNative,
    };
    final Map<String, Color> barColors = {};
    final Map<String, String> trendByName = {};

    for (final bloc in LinguaFrancaBloc.values) {
      int blocSpeakers;
      String rowName;

      if (rivals != null) {
        blocSpeakers = rivals.speakers(bloc, gameState.countries);
        final lang = rivals.languages[bloc];
        rowName = lang == null ? bloc.label : '${lang.name} · ${bloc.label}';
        if (lang != null && lang.expands) {
          trendByName[rowName] = lang.surgeDays > 0
              ? 'Viral!'
              : 'Prestise ${lang.prestige.round()}';
        }
      } else {
        // Cadangan bila data pesaing belum tersedia (simpanan lama).
        blocSpeakers = 0;
        for (final c
        in gameState.countries.where((c) => c.regionalBloc == bloc)) {
          blocSpeakers +=
              (c.totalPopulation - c.deepSpeakers).clamp(0, c.totalPopulation);
        }
        rowName = bloc.label;
      }

      standings[rowName] = blocSpeakers;
      barColors[rowName] = _blocColor(bloc);
    }

    final sorted = standings.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    double ratioOf(int v) =>
        totalPop == 0 ? 0.0 : (v / totalPop).clamp(0.0, 1.0).toDouble();

    return [
      for (var i = 0; i < sorted.length; i++)
        _Entry(
          rank: i + 1,
          name: sorted[i].key,
          value: sorted[i].value,
          ratio: ratioOf(sorted[i].value),
          isPlayer: sorted[i].key == playerKey,
          color: sorted[i].key == playerKey
              ? _Palette.player
              : (barColors[sorted[i].key] ?? const Color(0xFF0288D1)),
          trend: trendByName[sorted[i].key],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final gameState = widget.gameState;
    final entries = _buildEntries(gameState);
    final player = entries.firstWhere((e) => e.isPlayer);

    final size = MediaQuery.sizeOf(context);
    const inset = 12.0;
    final availW = size.width - inset * 2;
    final availH = size.height - inset * 2;
    final landscape = size.width >= 700 && size.width > size.height * 1.05;

    final double designW = landscape
        ? availW.clamp(700.0, 760.0).toDouble()
        : availW.clamp(340.0, 440.0).toDouble();
    final double designH = landscape
        ? availH.clamp(440.0, 480.0).toDouble()
        : availH.clamp(540.0, 680.0).toDouble();

    final list = _RankList(entries: entries);
    final summary = _PlayerSummary(
      rank: player.rank,
      total: entries.length,
      ratio: player.ratio,
      languageName: gameState.languageName,
    );

    Widget body;
    if (landscape) {
      body = Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 13, child: list),
            const SizedBox(width: 10),
            Expanded(
              flex: 8,
              child: _InsightPanel(
                entries: entries,
                player: player,
                totalPop: gameState.totalGlobalPopulation,
                showLegend: false,
              ),
            ),
          ],
        ),
      );
    } else {
      body = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: _SegmentedTabs(
              index: _tab,
              onChanged: (i) => setState(() => _tab = i),
              items: const [
                (Icons.format_list_numbered_rounded, 'Peringkat'),
                (Icons.donut_large_rounded, 'Grafik'),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: _tab == 0
                  ? Column(
                children: [
                  summary,
                  const SizedBox(height: 8),
                  Expanded(child: list),
                ],
              )
                  : _InsightPanel(
                entries: entries,
                player: player,
                totalPop: gameState.totalGlobalPopulation,
                showLegend: true,
              ),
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
          _Header(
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

// ─────────────────────────────────────────────────────────────────────────────
//  KOMPONEN UMUM
// ─────────────────────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────────────────────
//  HEADER & RINGKASAN
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final bool compact;
  final VoidCallback onClose;

  const _Header({required this.compact, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _Palette.line)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
              ),
              borderRadius: BorderRadius.circular(11),
              boxShadow: [
                BoxShadow(
                  color: _Palette.gold.withValues(alpha: 0.45),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  compact
                      ? 'HEGEMONI BAHASA DUNIA'
                      : 'PERINGKAT HEGEMONI BAHASA DUNIA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 14 : 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                    color: _Palette.ink,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Penutur fasih melawan bahasa-bahasa dunia yang terus bergerak',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: _Palette.muted),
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
                color: _Palette.surface,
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

/// Strip ringkas (mode potret): posisi bahasa pemain di antara poros bahasa.
class _PlayerSummary extends StatelessWidget {
  final int rank;
  final int total;
  final double ratio;
  final String languageName;

  const _PlayerSummary({
    required this.rank,
    required this.total,
    required this.ratio,
    required this.languageName,
  });

  @override
  Widget build(BuildContext context) {
    final isLeader = rank == 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _Palette.playerFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _Palette.player.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            isLeader ? Icons.military_tech_rounded : Icons.flag_rounded,
            size: 18,
            color: _Palette.playerText,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              isLeader
                  ? '$languageName memimpin dunia'
                  : '$languageName di posisi #$rank dari $total',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: _Palette.playerDeep,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: _Palette.player,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _pct(ratio),
              style: const TextStyle(
                fontSize: 10.5,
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
//  DAFTAR PERINGKAT (baris mengisi tinggi yang tersedia)
// ─────────────────────────────────────────────────────────────────────────────

class _RankList extends StatelessWidget {
  final List<_Entry> entries;

  const _RankList({required this.entries});

  @override
  Widget build(BuildContext context) {
    // Skala bilah relatif terhadap pemimpin agar perbedaan terlihat jelas.
    final maxRatio =
    entries.fold<double>(0.0, (m, e) => max(m, e.ratio)).clamp(0.01, 1.0);

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(height: 5),
          Expanded(
            child: _RankRow(
              entry: entries[i],
              barRatio: (entries[i].ratio / maxRatio).clamp(0.0, 1.0).toDouble(),
            ),
          ),
        ],
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  final _Entry entry;
  final double barRatio;

  const _RankRow({required this.entry, required this.barRatio});

  Color get _rankColor {
    switch (entry.rank) {
      case 1:
        return _Palette.gold;
      case 2:
        return _Palette.silver;
      case 3:
        return _Palette.bronze;
      default:
        return entry.isPlayer ? _Palette.player : _Palette.neutralRank;
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final medal = e.rank <= 3 || e.isPlayer;

    // Muncul bertahap: baris lebih bawah sedikit lebih lambat.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (e.rank - 1) * 50),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 8),
          child: child,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: e.isPlayer ? _Palette.playerFill : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: e.isPlayer ? _Palette.player : _Palette.line,
            width: e.isPlayer ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _rankColor,
                shape: BoxShape.circle,
                boxShadow: e.rank <= 3
                    ? [
                  BoxShadow(
                    color: _rankColor.withValues(alpha: 0.5),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ]
                    : null,
              ),
              child: Text(
                '#${e.rank}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: medal ? Colors.white : _Palette.neutralRankText,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FitLeft(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            e.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: e.isPlayer
                                  ? _Palette.playerDeep
                                  : _Palette.ink,
                            ),
                          ),
                        ),
                        if (e.isPlayer) ...[
                          const SizedBox(width: 5),
                          _MiniBadge(label: 'ANDA', color: _Palette.player),
                        ],
                        if (!e.isPlayer && e.trend != null) ...[
                          const SizedBox(width: 5),
                          _MiniBadge(
                            label: e.trend!,
                            color: e.color,
                            soft: true,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    _RatioBar(ratio: barRatio, color: e.color),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _compactFmt.format(e.value),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: e.isPlayer ? _Palette.playerText : _Palette.ink,
                    height: 1.1,
                  ),
                ),
                Text(
                  _pct(e.ratio),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _Palette.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool soft;

  const _MiniBadge({
    required this.label,
    required this.color,
    this.soft = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: soft ? color.withValues(alpha: 0.15) : color,
        borderRadius: BorderRadius.circular(5),
        border: soft ? Border.all(color: color.withValues(alpha: 0.5)) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w900,
          color: soft ? color : Colors.white,
          letterSpacing: soft ? 0 : 0.5,
        ),
      ),
    );
  }
}

class _RatioBar extends StatelessWidget {
  final double ratio;
  final Color color;

  const _RatioBar({required this.ratio, required this.color});

  @override
  Widget build(BuildContext context) {
    final double target = ratio.clamp(0.0, 1.0).toDouble();
    return Container(
      height: 7,
      decoration: BoxDecoration(
        color: _Palette.line,
        borderRadius: BorderRadius.circular(4),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: LinearGradient(
                colors: [Color.lerp(color, Colors.white, 0.35)!, color],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  PANEL GRAFIK (donut pangsa + statistik)
// ─────────────────────────────────────────────────────────────────────────────

class _InsightPanel extends StatelessWidget {
  final List<_Entry> entries;
  final _Entry player;
  final int totalPop;
  final bool showLegend;

  const _InsightPanel({
    required this.entries,
    required this.player,
    required this.totalPop,
    required this.showLegend,
  });

  @override
  Widget build(BuildContext context) {
    final leader = entries.first;
    final second = entries.length > 1 ? entries[1] : null;

    // Selisih penting: jarak ke pemimpin, atau keunggulan atas peringkat 2.
    final String gapLabel;
    final String gapValue;
    final Color gapColor;
    if (player.rank == 1 && second != null) {
      gapLabel = 'Unggul atas #2';
      gapValue = '+${_compactFmt.format(player.value - second.value)}';
      gapColor = _Palette.playerText;
    } else {
      gapLabel = 'Selisih ke #1';
      gapValue = '-${_compactFmt.format(max(0, leader.value - player.value))}';
      gapColor = const Color(0xFFD32F2F);
    }

    final stats = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatLine(
          label: 'Pemimpin',
          value: leader.isPlayer ? 'Anda' : leader.name.split(' · ').first,
          color: leader.color,
        ),
        _StatLine(label: gapLabel, value: gapValue, color: gapColor),
        _StatLine(
          label: 'Populasi dunia',
          value: _compactFmt.format(totalPop),
          color: _Palette.ink,
          isLast: true,
        ),
      ],
    );

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.donut_large_rounded, size: 15, color: _Palette.faint),
              SizedBox(width: 5),
              Text(
                'PANGSA PENUTUR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: _Palette.muted,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(builder: (context, c) {
              final side = min(c.maxWidth, c.maxHeight).clamp(80.0, 300.0);
              return Center(
                child: SizedBox(
                  width: side.toDouble(),
                  height: side.toDouble(),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOutCubic,
                          builder: (context, p, _) => CustomPaint(
                            painter: _SharePainter(
                              entries: entries,
                              progress: p,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(side * 0.22),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'POSISI ANDA',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: _Palette.muted,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text(
                                '#${player.rank}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: _Palette.playerText,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                '${_pct(player.ratio)} dunia',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: _Palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          if (showLegend) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 64,
              child: _FitLeft(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 3,
                  children: [
                    for (final e in entries)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: e.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            e.isPlayer ? 'Anda' : e.name.split(' · ').first,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                              e.isPlayer ? FontWeight.w900 : FontWeight.w600,
                              color: _Palette.slate,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          stats,
          const SizedBox(height: 4),
          const Text(
            'Pangsa dinormalkan; satu orang bisa menguasai beberapa bahasa.',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 9, color: _Palette.faint),
          ),
        ],
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isLast;

  const _StatLine({
    required this.label,
    required this.value,
    required this.color,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: _Palette.surface)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _Palette.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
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

class _SharePainter extends CustomPainter {
  final List<_Entry> entries;
  final double progress;

  _SharePainter({required this.entries, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 24.0;
    final radius = min(size.width, size.height) / 2 - strokeWidth / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = _Palette.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final sum = entries.fold<double>(0.0, (a, e) => a + e.value);
    if (sum <= 0) return;

    final visible = entries.where((e) => e.value > 0).toList();
    final gap = visible.length > 1 ? 0.035 : 0.0;
    double start = -pi / 2;

    for (final e in visible) {
      final sweep = (e.value / sum) * 2 * pi * progress;
      final draw = sweep - gap;
      if (draw > 0) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          draw,
          false,
          Paint()
            ..color = e.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = e.isPlayer ? strokeWidth + 5 : strokeWidth
            ..strokeCap = StrokeCap.butt,
        );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _SharePainter old) =>
      old.progress != progress || old.entries != entries;
}