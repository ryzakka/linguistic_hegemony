import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../map/presentation/world_map_controller.dart';
import '../domain/bases.dart';
import 'game_controller.dart';

/// Tombol "Sayap" ringkas.
///  • KETUK  → muncul kartu info singkat di sampingnya.
///  • TAHAN  → cincin terisi, lalu tombol terlepas dan bisa diseret ke negara
///             sasaran. Negara disorot hijau (layak) / merah (belum layak).
///  • LEPAS  → di atas negara = mendirikan sayap; dekat tombol = batal.
class WingDragButton extends ConsumerStatefulWidget {
  const WingDragButton({super.key});

  @override
  ConsumerState<WingDragButton> createState() => _WingDragButtonState();
}

class _WingDragButtonState extends ConsumerState<WingDragButton>
    with SingleTickerProviderStateMixin {
  static const Color _teal = Color(0xFF00ADB5);
  static const Color _ink = Color(0xFF0F172A);
  static const Duration _holdDelay = Duration(milliseconds: 260);

  late final AnimationController _charge =
  AnimationController(vsync: this, duration: _holdDelay);

  Offset? _start;
  Offset? _last;
  Timer? _hideTimer;

  String? _msg;
  bool? _msgOk; // null = info netral

  @override
  void dispose() {
    _hideTimer?.cancel();
    _charge.dispose();
    super.dispose();
  }

  void _say(String text, {bool? ok}) {
    _hideTimer?.cancel();
    setState(() {
      _msg = text;
      _msgOk = ok;
    });
    _hideTimer = Timer(const Duration(seconds: 4), _dismiss);
  }

  void _dismiss() {
    _hideTimer?.cancel();
    if (mounted && _msg != null) setState(() => _msg = null);
  }

  void _resetCharge() {
    if (_charge.value != 0) _charge.reverse();
  }

  void _onStart() {
    _charge.value = 0;
    _start = null;
    _last = null;
    _dismiss();
  }

  void _onUpdate(DragUpdateDetails d) {
    _start ??= d.globalPosition;
    _last = d.globalPosition;
    final map = ref.read(worldMapControllerProvider);
    final country = map.countryAtGlobal(d.globalPosition);
    if (country == null) {
      map.clearHover();
      return;
    }
    final check =
    ref.read(gameControllerProvider.notifier).checkPlayerWingSite(country.id);
    map.setHover(WingHover(
      countryId: country.id,
      countryName: country.name,
      ok: check.ok,
      message: check.message,
    ));
  }

  void _onEnd(DraggableDetails details) {
    final map = ref.read(worldMapControllerProvider);
    map.clearHover();
    final start = _start;
    final end = _last;
    _start = null;
    _last = null;
    if (start == null || end == null || (end - start).distance < 60) return;
    final country = map.countryAtGlobal(end);
    if (country == null) {
      _say('Lepaskan tepat di atas negara sasaran.', ok: false);
      return;
    }
    final result = ref
        .read(gameControllerProvider.notifier)
        .foundPlayerWing(country.id);
    _say(result.message, ok: result.ok);
  }

  @override
  Widget build(BuildContext context) {
    final used =
    ref.watch(gameControllerProvider.select((s) => s.playerWings.length));
    final map = ref.read(worldMapControllerProvider);
    final full = used >= maxPlayerWings;
    final color = full ? const Color(0xFF94A3B8) : _teal;

    final button = SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Cincin pengisian saat ditahan.
          AnimatedBuilder(
            animation: _charge,
            builder: (_, __) => SizedBox(
              width: 42,
              height: 42,
              child: CircularProgressIndicator(
                value: _charge.value,
                strokeWidth: 3,
                color: const Color(0xFF5EEAD4),
                backgroundColor: Colors.transparent,
              ),
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _ink.withValues(alpha: 0.82),
              border: Border.all(color: color, width: 1.6),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black38, blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: Icon(Icons.hub_rounded, size: 19, color: color),
          ),
          // Lencana jumlah sayap.
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _ink, width: 1.4),
              ),
              child: Text(
                '$used/$maxPlayerWings',
                style: const TextStyle(
                  fontSize: 8.5,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final draggable = Listener(
      onPointerDown: (_) => _charge.forward(),
      onPointerUp: (_) => _resetCharge(),
      onPointerCancel: (_) => _resetCharge(),
      child: LongPressDraggable<String>(
        data: 'wing',
        delay: _holdDelay,
        hapticFeedbackOnStart: true,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: _onStart,
        onDragUpdate: _onUpdate,
        onDragEnd: _onEnd,
        childWhenDragging: Opacity(opacity: 0.35, child: button),
        feedback: _DragFeedback(hover: map.wingHover),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _say(ref.read(gameControllerProvider.notifier).wingButtonHint()),
          child: button,
        ),
      ),
    );

    final accent = _msgOk == null
        ? _teal
        : (_msgOk! ? const Color(0xFF22C55E) : const Color(0xFFEF4444));

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        draggable,
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween(begin: const Offset(-0.1, 0), end: Offset.zero)
                  .animate(anim),
              child: child,
            ),
          ),
          child: _msg == null
              ? const SizedBox.shrink(key: ValueKey('none'))
              : GestureDetector(
            key: ValueKey(_msg),
            onTap: _dismiss,
            child: Container(
              margin: const EdgeInsets.only(left: 6, top: 2),
              constraints: const BoxConstraints(maxWidth: 250),
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: _ink.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accent, width: 1.4),
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 8),
                ],
              ),
              child: Text(
                _msg!,
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu kecil yang mengikuti jari: nama negara + alasan layak / belum layak.
class _DragFeedback extends StatelessWidget {
  final ValueNotifier<WingHover?> hover;
  const _DragFeedback({required this.hover});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ValueListenableBuilder<WingHover?>(
        valueListenable: hover,
        builder: (_, h, __) {
          final c = h == null
              ? const Color(0xFF00ADB5)
              : (h.ok ? const Color(0xFF22C55E) : const Color(0xFFEF4444));
          return FractionalTranslation(
            translation: const Offset(-0.5, -1.45),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 240),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c, width: 2),
                boxShadow: [
                  BoxShadow(color: c.withValues(alpha: 0.4), blurRadius: 12),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        h == null
                            ? Icons.hub_rounded
                            : (h.ok
                            ? Icons.check_circle_rounded
                            : Icons.block_rounded),
                        size: 14,
                        color: c,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          h?.countryName ?? 'Seret ke negara sasaran',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (h != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      h.message,
                      style: TextStyle(
                        fontSize: 9.5,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                        color: h.ok
                            ? const Color(0xFFA5D6A7)
                            : const Color(0xFFEF9A9A),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}