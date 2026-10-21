import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/country.dart';
import '../domain/game_state.dart';
import 'game_controller.dart';
import '../domain/bases.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  PALET
// ─────────────────────────────────────────────────────────────────────────────

class _Palette {
  const _Palette._();

  static const Color ink = Color(0xFF1E293B);
  static const Color slate = Color(0xFF475569);
  static const Color muted = Color(0xFF64748B);
  static const Color faint = Color(0xFF94A3B8);
  static const Color line = Color(0xFFE2E8F0);
  static const Color surface = Color(0xFFF1F5F9);

  static const Color indigo = Color(0xFF3949AB);
  static const Color indigoSoft = Color(0xFFE8EAF6);

  static const Color ally = Color(0xFF43A047);
  static const Color allyDeep = Color(0xFF2E7D32);
  static const Color swing = Color(0xFFFFB300);
  static const Color swingDeep = Color(0xFFF57C00);
  static const Color hostile = Color(0xFFE53935);
  static const Color hostileDeep = Color(0xFFD32F2F);
}

Color _stanceColor(CouncilStance s) {
  switch (s) {
    case CouncilStance.ally:
      return _Palette.ally;
    case CouncilStance.swing:
      return _Palette.swing;
    case CouncilStance.hostile:
      return _Palette.hostile;
  }
}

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

/// Mengecilkan isi otomatis bila ruang kurang, tanpa overflow/gulir.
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

enum _CouncilTab { sidang, p5, kaukus, landmark }

// ─────────────────────────────────────────────────────────────────────────────
//  DIALOG — HUD satu layar, tanpa gulir
// ─────────────────────────────────────────────────────────────────────────────

class PoliticalCouncilDialog extends ConsumerStatefulWidget {
  const PoliticalCouncilDialog({super.key});

  @override
  ConsumerState<PoliticalCouncilDialog> createState() =>
      _PoliticalCouncilDialogState();
}

class _PoliticalCouncilDialogState
    extends ConsumerState<PoliticalCouncilDialog> {
  _CouncilTab _tab = _CouncilTab.sidang;
  LinguaFrancaBloc _selectedBloc = LinguaFrancaBloc.values.first;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider);
    final ctrl = ref.read(gameControllerProvider.notifier);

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

    // Layar landscape: Sidang & P5 digabung. Potret: dipisah.
    final tabs = landscape
        ? const [_CouncilTab.sidang, _CouncilTab.kaukus, _CouncilTab.landmark]
        : const [
      _CouncilTab.sidang,
      _CouncilTab.p5,
      _CouncilTab.kaukus,
      _CouncilTab.landmark,
    ];
    var tab = _tab;
    if (!tabs.contains(tab)) {
      tab = tab == _CouncilTab.p5 ? _CouncilTab.sidang : _CouncilTab.sidang;
    }

    final Widget content;
    switch (tab) {
      case _CouncilTab.p5:
        content = _P5Card(state: state);
        break;
      case _CouncilTab.kaukus:
        content = _CaucusView(
          state: state,
          ctrl: ctrl,
          landscape: landscape,
          selected: _selectedBloc,
          onSelect: (b) => setState(() => _selectedBloc = b),
        );
        break;
      case _CouncilTab.landmark:
        content = _WondersView(state: state, ctrl: ctrl);
        break;
      default:
        content = _SessionView(
          state: state,
          ctrl: ctrl,
          landscape: landscape,
        );
    }

    String labelOf(_CouncilTab t) {
      switch (t) {
        case _CouncilTab.sidang:
          return landscape ? 'Sidang & Kursi P5' : 'Sidang';
        case _CouncilTab.p5:
          return 'Kursi P5';
        case _CouncilTab.kaukus:
          return landscape ? 'Kaukus & Lobi Negara' : 'Kaukus';
        case _CouncilTab.landmark:
          return landscape ? 'Landmark Kawasan (8)' : 'Landmark';
      }
    }

    IconData iconOf(_CouncilTab t) {
      switch (t) {
        case _CouncilTab.sidang:
          return Icons.how_to_vote_rounded;
        case _CouncilTab.p5:
          return Icons.gavel_rounded;
        case _CouncilTab.kaukus:
          return Icons.groups_rounded;
        case _CouncilTab.landmark:
          return Icons.fort_rounded;
      }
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
            state: state,
            compact: !landscape,
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: _SegmentedTabs(
              index: tabs.indexOf(tab),
              onChanged: (i) => setState(() => _tab = tabs[i]),
              items: [for (final t in tabs) (iconOf(t), labelOf(t))],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(key: ValueKey(tab), child: content),
              ),
            ),
          ),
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
  final Color? color;
  final Color? borderColor;

  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(10),
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor ?? _Palette.line),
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

class _CardTitle extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? trailing;

  const _CardTitle({required this.icon, required this.text, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: _Palette.faint),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: _Palette.muted,
              letterSpacing: 0.6,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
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
                  padding:
                  const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                  decoration: BoxDecoration(
                    color: i == index ? _Palette.indigo : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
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
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  final bool solid;

  const _Pill({required this.text, required this.color, this.solid = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(7),
        border: solid ? null : Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
          color: solid ? Colors.white : color,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  HEADER
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final GameState state;
  final bool compact;
  final VoidCallback onClose;

  const _Header({
    required this.state,
    required this.compact,
    required this.onClose,
  });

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
              color: _Palette.indigoSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: _Palette.indigo,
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
                      ? 'DEWAN HEGEMONI'
                      : 'DEWAN HEGEMONI BANGSA-BANGSA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 14 : 16,
                    fontWeight: FontWeight.w900,
                    color: _Palette.ink,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                _FitLeft(
                  child: Row(
                    children: [
                      _VoteDot(
                        color: _Palette.ally,
                        text: '${state.councilAllyVotes} Sekutu',
                      ),
                      const SizedBox(width: 10),
                      _VoteDot(
                        color: _Palette.swing,
                        text: '${state.councilSwingVotes} Goyah',
                      ),
                      const SizedBox(width: 10),
                      _VoteDot(
                        color: _Palette.hostile,
                        text: '${state.councilHostileVotes} Oposisi',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _Palette.ally.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome,
                    size: 12, color: _Palette.allyDeep),
                const SizedBox(width: 4),
                Text(
                  '${state.culturalPoints} CIP',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: _Palette.allyDeep,
                  ),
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

class _VoteDot extends StatelessWidget {
  final Color color;
  final String text;

  const _VoteDot({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: _Palette.muted,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB SIDANG: hemisiklus kursi + resolusi (+ P5 di layar landscape)
// ─────────────────────────────────────────────────────────────────────────────

class _SessionView extends StatelessWidget {
  final GameState state;
  final GameController ctrl;
  final bool landscape;

  const _SessionView({
    required this.state,
    required this.ctrl,
    required this.landscape,
  });

  @override
  Widget build(BuildContext context) {
    final left = Column(
      children: [
        Expanded(flex: 11, child: _SeatsCard(state: state)),
        const SizedBox(height: 8),
        Expanded(flex: 10, child: _ResolutionCard(state: state, ctrl: ctrl)),
      ],
    );

    if (!landscape) return left;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 6, child: left),
        const SizedBox(width: 10),
        Expanded(flex: 4, child: _P5Card(state: state)),
      ],
    );
  }
}

class _SeatsCard extends StatelessWidget {
  final GameState state;

  const _SeatsCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final ally = state.councilAllyVotes;
    final swing = state.councilSwingVotes;
    final hostile = state.councilHostileVotes;
    final total = ally + swing + hostile;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            icon: Icons.event_seat_rounded,
            text: 'KOMPOSISI KURSI PARLEMEN DUNIA',
            trailing: _Pill(text: '$total kursi', color: _Palette.indigo),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LayoutBuilder(builder: (context, c) {
              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, p, _) => CustomPaint(
                        painter: _HemicyclePainter(
                          ally: ally,
                          swing: swing,
                          hostile: hostile,
                          progress: p,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$ally',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: _Palette.allyDeep,
                              height: 1.0,
                            ),
                          ),
                          const Text(
                            'SUARA SEKUTU',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: _Palette.muted,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _SeatLegend(
                  color: _Palette.ally,
                  label: 'Sekutu',
                  value: ally,
                  deep: _Palette.allyDeep,
                ),
              ),
              Expanded(
                child: _SeatLegend(
                  color: _Palette.swing,
                  label: 'Goyah',
                  value: swing,
                  deep: _Palette.swingDeep,
                ),
              ),
              Expanded(
                child: _SeatLegend(
                  color: _Palette.hostile,
                  label: 'Oposisi',
                  value: hostile,
                  deep: _Palette.hostileDeep,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SeatLegend extends StatelessWidget {
  final Color color;
  final Color deep;
  final String label;
  final int value;

  const _SeatLegend({
    required this.color,
    required this.deep,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            '$label: $value',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: deep,
            ),
          ),
        ),
      ],
    );
  }
}

/// Hemisiklus: tiap titik = satu kursi, dikelompokkan kiri→kanan
/// (Sekutu · Goyah · Oposisi).
class _HemicyclePainter extends CustomPainter {
  final int ally;
  final int swing;
  final int hostile;
  final double progress;

  _HemicyclePainter({
    required this.ally,
    required this.swing,
    required this.hostile,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = ally + swing + hostile;
    if (total <= 0 || size.width <= 0 || size.height <= 0) return;

    final center = Offset(size.width / 2, size.height - 4);
    final outerR = min(size.width / 2 - 8, size.height - 10);
    if (outerR <= 20) return;

    final rows = total >= 48 ? 5 : (total >= 28 ? 4 : 3);
    final innerR = outerR * 0.5;
    final radii = <double>[
      for (var i = 0; i < rows; i++)
        rows == 1 ? outerR : innerR + (outerR - innerR) * i / (rows - 1),
    ];
    final sumR = radii.fold<double>(0, (a, b) => a + b);

    final perRow = <int>[
      for (final r in radii) max(1, (total * r / sumR).round()),
    ];
    // Selaraskan jumlah kursi dengan total
    var diff = total - perRow.fold<int>(0, (a, b) => a + b);
    var idx = rows - 1;
    while (diff != 0) {
      if (diff > 0) {
        perRow[idx] += 1;
        diff -= 1;
      } else if (perRow[idx] > 1) {
        perRow[idx] -= 1;
        diff += 1;
      }
      idx = (idx - 1 + rows) % rows;
    }

    final seats = <({double angle, double r})>[];
    for (var i = 0; i < rows; i++) {
      final n = perRow[i];
      for (var j = 0; j < n; j++) {
        seats.add((angle: pi * (1 - (j + 0.5) / n), r: radii[i]));
      }
    }
    // Kiri → kanan; seri dipecah dengan radius
    seats.sort((a, b) {
      final c = b.angle.compareTo(a.angle);
      return c != 0 ? c : a.r.compareTo(b.r);
    });

    final rowGap = rows > 1 ? (outerR - innerR) / (rows - 1) : outerR;
    final arcGap = pi * innerR / max(1, perRow.first);
    final dotR = max(2.0, min(rowGap, arcGap) * 0.38);

    final visibleCount = (seats.length * progress).ceil();
    for (var i = 0; i < seats.length && i < visibleCount; i++) {
      final s = seats[i];
      final Color color = i < ally
          ? _Palette.ally
          : (i < ally + swing ? _Palette.swing : _Palette.hostile);
      final p = center + Offset(cos(s.angle), -sin(s.angle)) * s.r;
      canvas.drawCircle(p, dotR, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _HemicyclePainter old) =>
      old.ally != ally ||
          old.swing != swing ||
          old.hostile != hostile ||
          old.progress != progress;
}

class _ResolutionCard extends StatelessWidget {
  final GameState state;
  final GameController ctrl;

  const _ResolutionCard({required this.state, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final res = state.activeResolution;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            icon: Icons.description_rounded,
            text: 'RESOLUSI AKTIF',
            trailing: res == null
                ? null
                : _Pill(
              text: 'Voting ${res.daysUntilVote} hr',
              color: _Palette.hostileDeep,
              solid: true,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: res == null
                ? const Center(
              child: Text(
                'Majelis sedang reses. Resolusi berikutnya akan diajukan dalam beberapa minggu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: _Palette.muted,
                  height: 1.35,
                ),
              ),
            )
                : Container(
              width: double.infinity,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _Palette.swing),
              ),
              child: _FitTop(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      res.title,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: _Palette.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      res.description,
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.3,
                        color: _Palette.slate,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 13, color: _Palette.allyDeep),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Menang: ${res.passEffectText}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: _Palette.allyDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.cancel_rounded,
                            size: 13, color: _Palette.hostileDeep),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Kalah: ${res.failEffectText}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: _Palette.hostileDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 38,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _Palette.indigo,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _Palette.line,
                disabledForegroundColor: _Palette.faint,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: state.culturalPoints >= 12
                  ? () => ctrl.holdGlobalDiplomaticReception()
                  : null,
              icon: const Icon(Icons.campaign_rounded, size: 16),
              label: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Jamuan Diplomasi · 12 CIP (+3 Sekutu, −Ancaman)',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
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
//  KARTU P5
// ─────────────────────────────────────────────────────────────────────────────

class _P5Card extends StatelessWidget {
  final GameState state;

  const _P5Card({required this.state});

  @override
  Widget build(BuildContext context) {
    final superpowers =
    state.countries.where((c) => c.isSuperpowerHub).toList();

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle(
            icon: Icons.gavel_rounded,
            text: 'PEMEGANG HAK VETO (P5)',
          ),
          const SizedBox(height: 4),
          const Text(
            'Sekutu bila fasih ≥38% atau dilobi. Di atas 45% dihitung "direbut" untuk syarat kemenangan.',
            style: TextStyle(fontSize: 10, color: _Palette.muted, height: 1.3),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < superpowers.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  Expanded(
                    child: _P5Row(
                      country: superpowers[i],
                      stance: superpowers[i].getCouncilStance(
                        state.globalThreat,
                      ),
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

class _P5Row extends StatelessWidget {
  final Country country;
  final CouncilStance stance;

  const _P5Row({required this.country, required this.stance});

  @override
  Widget build(BuildContext context) {
    final isAlly = stance == CouncilStance.ally;
    final color = _stanceColor(stance);
    final label = isAlly
        ? 'SEKUTU'
        : (stance == CouncilStance.swing ? 'NETRAL' : 'VETO LAWAN');
    final double fluency = country.deepFluencyRatio.clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isAlly ? const Color(0xFFE8F5E9) : _Palette.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isAlly ? _Palette.ally : const Color(0xFFCBD5E1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isAlly ? Icons.verified_user_rounded : Icons.gavel_rounded,
            size: 17,
            color: isAlly ? _Palette.allyDeep : _Palette.hostileDeep,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _FitLeft(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: _Palette.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  // Bilah kefasihan dengan penanda ambang 45%
                  SizedBox(
                    height: 8,
                    child: LayoutBuilder(builder: (context, c) {
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: _Palette.line,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: fluency,
                            child: Container(
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          Positioned(
                            left: c.maxWidth * 0.38 - 1,
                            top: -2,
                            child: Container(
                              width: 2,
                              height: 12,
                              color: _Palette.ink,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Fasih ${(fluency * 100).toStringAsFixed(1)}% · ${country.regionalBloc.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: _Palette.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _Pill(text: label, color: color, solid: true),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB KAUKUS & LOBI
// ─────────────────────────────────────────────────────────────────────────────

class _CaucusView extends StatelessWidget {
  final GameState state;
  final GameController ctrl;
  final bool landscape;
  final LinguaFrancaBloc selected;
  final ValueChanged<LinguaFrancaBloc> onSelect;

  const _CaucusView({
    required this.state,
    required this.ctrl,
    required this.landscape,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final blocList = _Card(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          for (var i = 0; i < LinguaFrancaBloc.values.length; i++) ...[
            if (i > 0) const SizedBox(height: 5),
            Expanded(
              child: _BlocRow(
                bloc: LinguaFrancaBloc.values[i],
                state: state,
                selected: LinguaFrancaBloc.values[i] == selected,
                onTap: () => onSelect(LinguaFrancaBloc.values[i]),
              ),
            ),
          ],
        ],
      ),
    );

    final members = _MembersCard(state: state, ctrl: ctrl, bloc: selected);

    if (landscape) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 5, child: blocList),
          const SizedBox(width: 10),
          Expanded(flex: 6, child: members),
        ],
      );
    }
    return Column(
      children: [
        Expanded(flex: 5, child: blocList),
        const SizedBox(height: 8),
        Expanded(flex: 5, child: members),
      ],
    );
  }
}

class _BlocRow extends StatelessWidget {
  final LinguaFrancaBloc bloc;
  final GameState state;
  final bool selected;
  final VoidCallback onTap;

  const _BlocRow({
    required this.bloc,
    required this.state,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final members =
    state.countries.where((c) => c.regionalBloc == bloc).toList();
    var ally = 0, swing = 0, hostile = 0;
    for (final c in members) {
      switch (c.getCouncilStance(state.globalThreat)) {
        case CouncilStance.ally:
          ally++;
          break;
        case CouncilStance.swing:
          swing++;
          break;
        case CouncilStance.hostile:
          hostile++;
          break;
      }
    }
    final color = _blocColor(bloc);
    final total = members.length;

    return Material(
      color: selected ? color.withValues(alpha: 0.10) : _Palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? color : _Palette.line,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          child: _FitLeft(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        bloc.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: _Palette.ink,
                        ),
                      ),
                    ),
                    Text(
                      '$ally/$total',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: _Palette.allyDeep,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Bilah tumpuk Sekutu / Goyah / Oposisi
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 7,
                    child: total == 0
                        ? Container(color: _Palette.line)
                        : Row(
                      children: [
                        if (ally > 0)
                          Expanded(
                            flex: ally,
                            child: Container(color: _Palette.ally),
                          ),
                        if (swing > 0)
                          Expanded(
                            flex: swing,
                            child: Container(color: _Palette.swing),
                          ),
                        if (hostile > 0)
                          Expanded(
                            flex: hostile,
                            child: Container(color: _Palette.hostile),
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
    );
  }
}

class _MembersCard extends StatelessWidget {
  final GameState state;
  final GameController ctrl;
  final LinguaFrancaBloc bloc;

  const _MembersCard({
    required this.state,
    required this.ctrl,
    required this.bloc,
  });

  @override
  Widget build(BuildContext context) {
    final members = state.countries
        .where((c) => c.regionalBloc == bloc)
        .toList()
      ..sort((a, b) => b.deepFluencyRatio.compareTo(a.deepFluencyRatio));
    final allyCount = members
        .where((c) =>
    c.getCouncilStance(state.globalThreat) == CouncilStance.ally)
        .length;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            icon: Icons.groups_rounded,
            text: bloc.label.toUpperCase(),
            trailing: _Pill(
              text: 'Sekutu $allyCount/${members.length}',
              color: const Color(0xFF0288D1),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ketuk negara non-sekutu untuk melobi (5 CIP).',
            style: TextStyle(fontSize: 10, color: _Palette.muted),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _FitTop(
              child: Align(
                alignment: Alignment.topLeft,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in members)
                      _MemberChip(
                        country: c,
                        stance: c.getCouncilStance(state.globalThreat),
                        canLobby: state.culturalPoints >= 5,
                        onLobby: () => ctrl.lobbyCouncilMember(c.id),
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

class _MemberChip extends StatelessWidget {
  final Country country;
  final CouncilStance stance;
  final bool canLobby;
  final VoidCallback onLobby;

  const _MemberChip({
    required this.country,
    required this.stance,
    required this.canLobby,
    required this.onLobby,
  });

  @override
  Widget build(BuildContext context) {
    final isAlly = stance == CouncilStance.ally;
    final color = _stanceColor(stance);
    final active = !isAlly && canLobby;

    return InkWell(
      onTap: active ? onLobby : null,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: color.withValues(alpha: 0.65)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              '${country.name} ${(country.deepFluencyRatio * 100).round()}%',
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: _Palette.ink,
              ),
            ),
            if (!isAlly) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: active ? _Palette.indigo : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Text(
                  '5 CIP',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB LANDMARK KAWASAN MAKRO
// ─────────────────────────────────────────────────────────────────────────────

class _WondersView extends StatelessWidget {
  final GameState state;
  final GameController ctrl;

  const _WondersView({required this.state, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final wonders = state.macroWonders;
    final rowCount = (wonders.length / 2).ceil();

    return Column(
      children: [
        for (var r = 0; r < rowCount; r++) ...[
          if (r > 0) const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                for (var k = 0; k < 2; k++) ...[
                  if (k > 0) const SizedBox(width: 8),
                  Expanded(
                    child: r * 2 + k < wonders.length
                        ? _WonderTile(
                      state: state,
                      ctrl: ctrl,
                      wonder: wonders[r * 2 + k],
                    )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _WonderTile extends StatelessWidget {
  final GameState state;
  final GameController ctrl;
  final dynamic wonder;

  const _WonderTile({
    required this.state,
    required this.ctrl,
    required this.wonder,
  });

  @override
  Widget build(BuildContext context) {
    final regionCountries = state.countries
        .where((c) => c.macroRegion == wonder.macroRegion)
        .toList();
    final double avgFluency = regionCountries.isEmpty
        ? 0.0
        : regionCountries.fold<double>(0.0, (s, c) => s + c.deepFluencyRatio) /
        regionCountries.length;

    final bool isBuilt = wonder.isBuilt as bool;
    final int cost = wonder.cipCost as int;
    final meets = avgFluency >= wonderMinAvgFluency;
    final canBuild = !isBuilt && meets && state.culturalPoints >= cost;
    final double progress =
    (avgFluency / wonderMinAvgFluency).clamp(0.0, 1.0).toDouble();

    const gold = Color(0xFFFFB300);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: isBuilt ? const Color(0xFFFFF8E1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isBuilt ? gold : _Palette.line,
          width: isBuilt ? 1.8 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: isBuilt ? gold : _Palette.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isBuilt ? Icons.auto_awesome_rounded : Icons.fort_rounded,
              size: 17,
              color: isBuilt ? Colors.white : _Palette.slate,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _FitLeft(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${wonder.macroRegion}'.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0288D1),
                    ),
                  ),
                  Text(
                    '${wonder.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: _Palette.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${wonder.effectSummary}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      height: 1.25,
                      color: _Palette.muted,
                    ),
                  ),
                  if (!isBuilt) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: _Palette.line,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                meets ? _Palette.ally : _Palette.swing,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${(avgFluency * 100).toStringAsFixed(0)}% / ${(wonderMinAvgFluency * 100).round()}%',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: meets
                                ? _Palette.allyDeep
                                : _Palette.swingDeep,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (isBuilt)
            const _Pill(text: 'BERDIRI', color: _Palette.ally, solid: true)
          else
            SizedBox(
              height: 28,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  canBuild ? _Palette.swingDeep : _Palette.line,
                  foregroundColor: canBuild ? Colors.white : _Palette.faint,
                  disabledBackgroundColor: _Palette.line,
                  disabledForegroundColor: _Palette.faint,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  minimumSize: Size.zero,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: canBuild
                    ? () => ctrl.buildMacroRegionalWonder(wonder.macroRegion)
                    : null,
                child: Text(
                  '$cost CIP',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}