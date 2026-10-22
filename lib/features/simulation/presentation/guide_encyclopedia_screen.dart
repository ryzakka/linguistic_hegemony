// ─────────────────────────────────────────────────────────────────────────────
//  PANDUAN, ENSIKLOPEDIA & TENTANG  •  Linguistic Hegemony
//
//  Berkas mandiri (tanpa dependensi ke berkas proyek lain). Isinya diambil dari
//  README.md "Panduan Bermain untuk Pemula". Gaya visual mengikuti
//  game_setup_screen.dart: backdrop glif, kartu carousel vertikal, tombol datar,
//  dan panel objek animasi (CustomPainter).
//
//  Cara membuka dari layar mana pun:
//      GuideEncyclopediaScreen.open(context);            // tab Panduan
//      GuideEncyclopediaScreen.open(context, tab: 1);    // tab Ensiklopedia
//      GuideEncyclopediaScreen.open(context, tab: 2);    // tab Tentang
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:math';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ── Info proyek (ubah di sini untuk tab TENTANG) ─────────────────────────────
const String _kGameTitle1 = 'LINGUISTIC';
const String _kGameTitle2 = 'HEGEMONY';
const String _kVersion = '1.2';
const String _kGenre = 'Strategi simulasi • Geopolitik bahasa';
const String _kEngine = 'Flutter & Riverpod';
const String _kDeveloper = ''; // isi nama pengembang bila ingin ditampilkan
const String _kContact = ''; // isi email / tautan bila ingin ditampilkan

class _C {
  const _C._();
  static const Color bg = Color(0xFFF6F8FA);
  static const Color ink = Color(0xFF203447);
  static const Color inkSoft = Color(0xFF687B8B);
  static const Color primary = Color(0xFF397FA6);
  static const Color primaryDeep = Color(0xFF2D6688);
  static const Color green = Color(0xFF3F9468);
  static const Color amber = Color(0xFFE9A93A);
  static const Color red = Color(0xFFD9503F);
  static const Color sea = Color(0xFF8CC6E6);
  static const Color land = Color(0xFFEFE9D8);
}

Color _tone(Color c) => Color.lerp(c, _C.ink, 0.38)!;
Color _inkA(double a) => _C.ink.withValues(alpha: a);
Color _whiteA(double a) => Colors.white.withValues(alpha: a);
Color _tint(Color c, double t) => Color.lerp(Colors.white, c, t)!;

Paint _pFill(Color c) => Paint()..color = c;

Paint _pStroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _pText(Canvas c, String s, Offset o, double size, Color col) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        fontSize: size,
        height: 1.0,
        fontWeight: FontWeight.w900,
        color: col,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
  tp.dispose();
}

void _pIcon(Canvas c, IconData i, Offset o, double size, Color col) {
  final tp = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(i.codePoint),
      style: TextStyle(
        fontSize: size,
        height: 1.0,
        fontFamily: i.fontFamily,
        package: i.fontPackage,
        color: col,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
  tp.dispose();
}

void _pDashed(Canvas c, Offset a, Offset b, Paint p,
    {double dash = 6, double gap = 5}) {
  final d = b - a;
  final len = d.distance;
  if (len == 0) return;
  final dir = d / len;
  double x = 0;
  while (x < len) {
    final e = min(x + dash, len);
    c.drawLine(a + dir * x, a + dir * e, p);
    x += dash + gap;
  }
}

Offset _quad(Offset a, Offset b, Offset c, double u) {
  final v = 1 - u;
  return a * (v * v) + b * (2 * v * u) + c * (u * u);
}

/// Teks dengan penanda **tebal** sederhana.
Widget _rich(String s, TextStyle base, {Color? boldColor}) {
  final parts = s.split('**');
  return Text.rich(
    TextSpan(
      children: [
        for (int i = 0; i < parts.length; i++)
          TextSpan(
            text: parts[i],
            style: i.isOdd
                ? TextStyle(
              fontWeight: FontWeight.w900,
              color: boldColor ?? base.color,
            )
                : null,
          ),
      ],
    ),
    style: base,
  );
}

double _pageDelta(PageController c, int i, int fallback) {
  double p = fallback.toDouble();
  if (c.hasClients && c.position.haveDimensions) p = c.page ?? p;
  return p - i;
}

KeyEventResult _arrowKeys(KeyEvent e, VoidCallback prev, VoidCallback next) {
  if (e is! KeyDownEvent) return KeyEventResult.ignored;
  if (e.logicalKey == LogicalKeyboardKey.arrowLeft ||
      e.logicalKey == LogicalKeyboardKey.arrowUp) {
    prev();
    return KeyEventResult.handled;
  }
  if (e.logicalKey == LogicalKeyboardKey.arrowRight ||
      e.logicalKey == LogicalKeyboardKey.arrowDown) {
    next();
    return KeyEventResult.handled;
  }
  return KeyEventResult.ignored;
}

class _DragAnywhere extends MaterialScrollBehavior {
  const _DragAnywhere();
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

// ─────────────────────────────────────────────────────────────────────────────
//  MODEL DATA
// ─────────────────────────────────────────────────────────────────────────────

/// Jenis objek ilustrasi yang digambar oleh [_ObjPainter].
enum _Art {
  goal,
  tiers,
  setup,
  play,
  cip,
  powers,
  tech,
  spread,
  crisis,
  country,
  rivals,
  bases,
  council,
  ai,
  strategy,
  tips,
  save,
  glossary,
  about,
  glyph,
  wave,
  flame,
}

sealed class _B {
  const _B();
}

class _P extends _B {
  final String t;
  const _P(this.t);
}

class _H extends _B {
  final String t;
  const _H(this.t);
}

class _L extends _B {
  final List<String> items;
  const _L(this.items);
}

class _T extends _B {
  final List<String> head;
  final List<List<String>> rows;
  const _T(this.head, this.rows);
}

class _N extends _B {
  final String t;
  final bool warn;
  const _N(this.t, {this.warn = false});
}

class _Chapter {
  final String kicker;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final _Art art;
  final List<(IconData, String)> rows;
  final List<_B> body;
  const _Chapter({
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.art,
    required this.rows,
    required this.body,
  });
}

enum _Cat {
  doktrin('Doktrin', Icons.flag_rounded, Color(0xFF2B8DBF), _Art.strategy),
  aksara('Aksara', Icons.edit_rounded, Color(0xFF6E5FC9), _Art.glyph),
  fonologi('Fonologi', Icons.graphic_eq_rounded, Color(0xFFC95C86), _Art.wave),
  kesulitan(
      'Kesulitan', Icons.local_fire_department_rounded, Color(0xFFD0673F), _Art.flame),
  penutur('Penutur', Icons.groups_rounded, Color(0xFF3F9468), _Art.tiers),
  gelembung(
      'Gelembung', Icons.bubble_chart_rounded, Color(0xFFCF8A1E), _Art.cip),
  kekuatan('Kekuatan', Icons.bolt_rounded, Color(0xFF1F9A8E), _Art.powers),
  teknologi(
      'Teknologi', Icons.account_tree_rounded, Color(0xFFB4559A), _Art.tech),
  jalur('Jalur', Icons.alt_route_rounded, Color(0xFF2B8DBF), _Art.spread),
  hambatan('Hambatan', Icons.block_rounded, Color(0xFF687B8B), _Art.crisis),
  krisis('Krisis', Icons.warning_amber_rounded, Color(0xFFD9503F), _Art.crisis),
  operasi('Operasi', Icons.campaign_rounded, Color(0xFF6E5FC9), _Art.country),
  pesaing('Pesaing', Icons.public_rounded, Color(0xFFC95C86), _Art.rivals),
  pangkalan('Pangkalan', Icons.hub_rounded, Color(0xFF1F9A8E), _Art.bases),
  dewan(
      'Dewan', Icons.account_balance_rounded, Color(0xFFCF8A1E), _Art.council),
  landmark(
      'Landmark', Icons.location_city_rounded, Color(0xFF3F9468), _Art.about),
  ai('Riset AI', Icons.smart_toy_rounded, Color(0xFFD9503F), _Art.ai),
  istilah('Istilah', Icons.menu_book_rounded, Color(0xFF397FA6), _Art.glossary);

  const _Cat(this.label, this.icon, this.color, this.art);
  final String label;
  final IconData icon;
  final Color color;
  final _Art art;
}

class _Entry {
  final _Cat cat;
  final String title;
  final String tagline;
  final String body;
  final List<(String, String)> facts;
  final IconData? icon;
  const _Entry(
      this.cat,
      this.title,
      this.tagline, {
        this.body = '',
        this.facts = const [],
        this.icon,
      });

  IconData get iconOf => icon ?? cat.icon;
}

// ─────────────────────────────────────────────────────────────────────────────
//  PAINTER OBJEK (koordinat ternormalisasi -100..100)
// ─────────────────────────────────────────────────────────────────────────────

class _ObjPainter extends CustomPainter {
  final _Art kind;
  final Color accent;
  final Animation<double> t;
  _ObjPainter(this.kind, this.accent, this.t) : super(repaint: t);

  /// Gelombang sinus; [k] bulat agar loop mulus (periode 24 dtk / k).
  double _w(double k, [double off = 0]) => sin(2 * pi * t.value * k + off);

  /// Gigi gergaji 0..1; [k] bulat agar loop mulus.
  double _saw(double k, [double off = 0]) {
    final v = (t.value * k + off) % 1.0;
    return v < 0 ? v + 1 : v;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width, size.height) / 200;
    if (s <= 0) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(s);
    switch (kind) {
      case _Art.goal:
        _goal(canvas);
      case _Art.tiers:
        _tiers(canvas);
      case _Art.setup:
        _setup(canvas);
      case _Art.play:
        _play(canvas);
      case _Art.cip:
        _cip(canvas);
      case _Art.powers:
        _powers(canvas);
      case _Art.tech:
        _tech(canvas);
      case _Art.spread:
        _spread(canvas);
      case _Art.crisis:
        _crisis(canvas);
      case _Art.country:
        _country(canvas);
      case _Art.rivals:
        _rivals(canvas);
      case _Art.bases:
        _bases(canvas);
      case _Art.council:
        _council(canvas);
      case _Art.ai:
        _ai(canvas);
      case _Art.strategy:
        _strategy(canvas);
      case _Art.tips:
        _tips(canvas);
      case _Art.save:
        _save(canvas);
      case _Art.glossary:
        _glossary(canvas);
      case _Art.about:
        _about(canvas);
      case _Art.glyph:
        _glyph(canvas);
      case _Art.wave:
        _wave(canvas);
      case _Art.flame:
        _flame(canvas);
    }
    canvas.restore();
  }

  // Globe (kemenangan) vs robot (riset AI).
  void _goal(Canvas c) {
    const g = Offset(-36, -4);
    c.drawCircle(g, 72, _pFill(accent.withValues(alpha: 0.12)));
    c.drawCircle(g, 52, _pFill(_C.sea));
    final lines = _pStroke(_whiteA(0.6), 1.2);
    final ph = 2 * pi * t.value;
    for (int k = 0; k < 3; k++) {
      final wd = cos(ph + k * pi / 3).abs();
      c.drawOval(Rect.fromCenter(center: g, width: 104 * wd, height: 104), lines);
    }
    for (final y in const [-26.0, 0.0, 26.0]) {
      final half = sqrt(52 * 52 - y * y);
      c.drawLine(g + Offset(-half, y), g + Offset(half, y), lines);
    }
    c.drawCircle(g, 52, _pStroke(_C.primaryDeep.withValues(alpha: 0.5), 2));
    c.drawCircle(g, 63, _pStroke(_inkA(0.10), 8));
    c.drawArc(Rect.fromCircle(center: g, radius: 63), -pi / 2, 2 * pi * 0.65,
        false, _pStroke(_C.green, 8));
    _pText(c, '65%', g, 24, _C.ink);

    const rb = Offset(64, 40);
    c.drawCircle(rb, 32, _pFill(Colors.white));
    c.drawCircle(rb, 32, _pStroke(_inkA(0.10), 7));
    final p = 0.2 + 0.75 * _saw(6);
    final hot = p > 0.85 && _w(24) > 0;
    c.drawArc(Rect.fromCircle(center: rb, radius: 32), -pi / 2, 2 * pi * p,
        false, _pStroke(hot ? _C.amber : _C.red, 7));
    _pIcon(c, Icons.smart_toy_rounded, rb, 34, _C.ink);
    _pIcon(c, Icons.emoji_events_rounded, const Offset(64, -52), 34, _C.amber);
  }

  // Empat tingkat penutur.
  void _tiers(Canvas c) {
    final cols = [_C.inkSoft, _C.amber, _C.green, accent];
    const hs = [34.0, 58.0, 82.0, 106.0];
    c.drawLine(const Offset(-96, 80), const Offset(96, 80), _pStroke(_inkA(0.2), 3));
    for (int i = 0; i < 4; i++) {
      final x = -86 + i * 44.0;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(x, 80 - hs[i], 38, hs[i]),
        topLeft: const Radius.circular(10),
        topRight: const Radius.circular(10),
      );
      c.drawRRect(rect, _pFill(cols[i].withValues(alpha: 0.88)));
      _pText(c, '${i + 1}', Offset(x + 19, 80 - hs[i] / 2), 20, Colors.white);
      final bob = -5 * max(0.0, _w(12, i * 0.9));
      _pIcon(c, Icons.person_rounded, Offset(x + 19, 80 - hs[i] - 16 + bob), 28,
          cols[i]);
      if (i >= 2) {
        _pIcon(c, Icons.check_circle_rounded, Offset(x + 34, 80 - hs[i] - 30), 16,
            _C.green);
      }
    }
  }

  // Tiga penggeser pengaturan + lima titik tahap.
  void _setup(Canvas c) {
    const icons = [
      Icons.speed_rounded,
      Icons.translate_rounded,
      Icons.graphic_eq_rounded
    ];
    final cols = [_C.amber, accent, _C.green];
    for (int i = 0; i < 3; i++) {
      final y = -48.0 + i * 44;
      final p = 0.5 + 0.38 * _w(6, i * 2.1);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(-58, y - 5, 140, 10), const Radius.circular(5)),
          _pFill(_inkA(0.12)));
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(-58, y - 5, 140 * p, 10), const Radius.circular(5)),
          _pFill(cols[i]));
      c.drawCircle(Offset(-58 + 140 * p, y), 13, _pFill(Colors.white));
      c.drawCircle(Offset(-58 + 140 * p, y), 13, _pStroke(cols[i], 4));
      _pIcon(c, icons[i], Offset(-82, y), 26, cols[i]);
    }
    final active = (_saw(2) * 5).floor();
    for (int i = 0; i < 5; i++) {
      c.drawCircle(Offset(-40 + i * 20.0, 84), i == active ? 6 : 4,
          _pFill(i <= active ? accent : _inkA(0.2)));
    }
  }

  // Layar permainan dengan gelembung dan jari mengetuk.
  void _play(Canvas c) {
    final r = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-88, -64, 176, 128), const Radius.circular(14));
    c.drawRRect(r, _pFill(const Color(0xFFDCEEF8)));
    c.save();
    c.clipRRect(r);
    final land = _pFill(_C.land);
    c.drawOval(Rect.fromCenter(center: const Offset(-48, -14), width: 70, height: 40), land);
    c.drawOval(Rect.fromCenter(center: const Offset(8, 20), width: 56, height: 34), land);
    c.drawOval(Rect.fromCenter(center: const Offset(52, -22), width: 62, height: 38), land);
    for (int i = 0; i < 3; i++) {
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(-82 + i * 16.0, -58, 12, 12), const Radius.circular(4)),
          _pFill(Colors.white));
    }
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(34, -58, 48, 12), const Radius.circular(6)),
        _pFill(Colors.white));
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(-82, 46, 44, 12), const Radius.circular(6)),
        _pFill(Colors.white));
    c.drawCircle(const Offset(-74, 52), 4, _pFill(_C.amber));
    c.drawCircle(const Offset(60, 50), 10, _pStroke(_C.green, 3.5));
    c.drawCircle(const Offset(80, 50), 10, _pStroke(_C.red, 3.5));
    c.restore();
    c.drawRRect(r, _pStroke(_inkA(0.5), 3));
    final bs = 1 + 0.12 * _w(12);
    c.drawCircle(const Offset(8, -4), 9 * bs, _pFill(const Color(0xFFF2C230)));
    _pIcon(c, Icons.touch_app_rounded, Offset(18, 14 + 4 * _w(12)), 34, _C.ink);
  }

  // Tumpukan koin CIP dan gelembung warna-warni.
  void _cip(Canvas c) {
    const x0 = -42.0;
    for (int i = 0; i < 4; i++) {
      final y = 60 - i * 13.0;
      c.drawRect(Rect.fromLTWH(x0 - 36, y, 72, 11), _pFill(const Color(0xFFC98E22)));
      c.drawOval(Rect.fromCenter(center: Offset(x0, y + 11), width: 72, height: 24),
          _pFill(const Color(0xFFC98E22)));
      c.drawOval(Rect.fromCenter(center: Offset(x0, y), width: 72, height: 24),
          _pFill(_C.amber));
    }
    _pText(c, 'CIP', const Offset(x0, 60 - 3 * 13.0), 12, _C.ink);
    const cols = [
      Color(0xFFF2C230),
      Color(0xFFE0524D),
      Color(0xFF9B59D0),
      Color(0xFFF08A3C),
      Color(0xFF3FB874),
    ];
    const xs = [30.0, 62.0, 90.0, 46.0, 76.0];
    for (int i = 0; i < 5; i++) {
      final u = _saw(4, i * 0.2);
      final y = 76 - 150 * u;
      final a = sin(pi * u).clamp(0.0, 1.0).toDouble();
      final o = Offset(xs[i], y);
      c.drawCircle(o, 12, _pFill(cols[i].withValues(alpha: 0.9 * a)));
      c.drawCircle(o + const Offset(-4, -4), 3, _pFill(_whiteA(0.7 * a)));
      _pText(c, '+', o + const Offset(1, 1), 12, _whiteA(a));
    }
  }

  // Empat meter.
  void _powers(Canvas c) {
    const icons = [
      Icons.bolt_rounded,
      Icons.workspace_premium_rounded,
      Icons.home_rounded,
      Icons.call_split_rounded,
    ];
    final cols = [_C.green, accent, _C.amber, _C.red];
    for (int i = 0; i < 4; i++) {
      final cx = -66 + i * 44.0;
      final p = 0.55 + 0.35 * _w(6, i * 1.7);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - 14, -38, 28, 110), const Radius.circular(10)),
          _pFill(_inkA(0.10)));
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - 14, 72 - 110 * p, 28, 110 * p),
              const Radius.circular(10)),
          _pFill(cols[i]));
      _pIcon(c, icons[i], Offset(cx, -58), 26, cols[i]);
    }
  }

  // Pohon teknologi.
  void _tech(Canvas c) {
    const n = [
      Offset(-80, 0),
      Offset(-36, -44),
      Offset(-36, 0),
      Offset(-36, 44),
      Offset(14, -62),
      Offset(14, -20),
      Offset(14, 20),
      Offset(14, 62),
      Offset(70, 0),
    ];
    const edges = [
      (0, 1), (0, 2), (0, 3), (1, 4), (1, 5), (2, 5), (2, 6), (3, 6), (3, 7),
      (4, 8), (5, 8), (6, 8), (7, 8),
    ];
    const done = {0, 1, 2, 3, 5};
    for (final (a, b) in edges) {
      final on = done.contains(a) && done.contains(b);
      c.drawLine(n[a], n[b], _pStroke(on ? accent : _inkA(0.2), on ? 3.5 : 2));
    }
    for (int i = 0; i < n.length; i++) {
      final r = i == 8 ? 16.0 : 12.0;
      if (done.contains(i)) {
        c.drawCircle(n[i], r, _pFill(accent));
        _pIcon(c, Icons.check_rounded, n[i], r * 1.3, Colors.white);
      } else if (i == 6 || i == 4) {
        final u = _saw(6, i * 0.3);
        c.drawCircle(n[i], r + 10 * u,
            _pStroke(accent.withValues(alpha: 0.5 * (1 - u)), 3));
        c.drawCircle(n[i], r, _pFill(Colors.white));
        c.drawCircle(n[i], r, _pStroke(accent, 3));
      } else {
        c.drawCircle(n[i], r, _pFill(Colors.white));
        c.drawCircle(n[i], r, _pStroke(_inkA(0.22), 2.5));
        _pIcon(c, i == 8 ? Icons.public_rounded : Icons.lock_rounded, n[i],
            r * 1.1, _inkA(0.35));
      }
    }
  }

  // Darat, laut, udara.
  void _spread(Canvas c) {
    const a = Offset(-72, 0);
    const b = Offset(72, -58);
    const d = Offset(72, 0);
    const e = Offset(72, 58);
    const airCtl = Offset(0, -98);
    const seaCtl = Offset(0, 98);
    final air = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(airCtl.dx, airCtl.dy, b.dx, b.dy);
    final sea = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(seaCtl.dx, seaCtl.dy, e.dx, e.dy);
    c.drawPath(air, _pStroke(accent.withValues(alpha: 0.35), 3));
    c.drawPath(sea, _pStroke(_C.primary.withValues(alpha: 0.35), 3));
    _pDashed(c, a, d, _pStroke(_C.green.withValues(alpha: 0.5), 3));

    for (final (o, col) in [(b, accent), (d, _C.green), (e, _C.primary)]) {
      c.drawCircle(o, 12, _pFill(Colors.white));
      c.drawCircle(o, 12, _pStroke(col, 3.5));
    }
    c.drawCircle(a, 16, _pFill(accent));
    c.drawCircle(a, 16, _pStroke(Colors.white, 3));
    _pIcon(c, Icons.star_rounded, a, 20, Colors.white);

    final u1 = _saw(4);
    final u2 = _saw(4, 0.33);
    final u3 = _saw(4, 0.66);
    _pIcon(c, Icons.flight_rounded, _quad(a, airCtl, b, u1) + const Offset(0, -2), 24, accent);
    _pIcon(c, Icons.train_rounded, Offset.lerp(a, d, u2)! + const Offset(0, -2), 24, _C.green);
    _pIcon(c, Icons.directions_boat_rounded, _quad(a, seaCtl, e, u3), 24, _C.primary);
  }

  // Belah ketupat krisis + tiga tahap.
  void _crisis(Canvas c) {
    const o = Offset(0, -14);
    final u = _saw(6);
    c.drawCircle(o, 46 + 40 * u, _pStroke(_C.red.withValues(alpha: 0.45 * (1 - u)), 4));
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(pi / 4);
    c.scale(1 + 0.06 * _w(12));
    final sq = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 66, height: 66),
        const Radius.circular(10));
    c.drawRRect(sq, _pFill(_C.red));
    c.drawRRect(sq, _pStroke(Colors.white, 4));
    c.restore();
    _pIcon(c, Icons.priority_high_rounded, o, 52, Colors.white);
    final active = (_saw(2) * 4).floor();
    final cols = [_C.amber, const Color(0xFFF08A3C), _C.red];
    for (int i = 0; i < 3; i++) {
      final h = 14.0 + i * 10;
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(-37 + i * 28.0, 86 - h, 22, h), const Radius.circular(5)),
          _pFill(i < active ? cols[i] : _inkA(0.12)));
    }
  }

  // Donat penutur + bilah paparan/kefasihan.
  void _country(Canvas c) {
    const ctr = Offset(-28, 0);
    const r = 48.0;
    final vals = [0.22, 0.26, 0.32, 0.20];
    final cols = [_C.inkSoft.withValues(alpha: 0.35), _C.amber, _C.green, accent];
    double a0 = -pi / 2 + 2 * pi * _saw(1);
    for (int i = 0; i < 4; i++) {
      final sw = 2 * pi * vals[i];
      c.drawArc(Rect.fromCircle(center: ctr, radius: r), a0, sw - 0.05, false,
          _pStroke(cols[i], 26)..strokeCap = StrokeCap.butt);
      a0 += sw;
    }
    _pIcon(c, Icons.flag_rounded, ctr, 30, _C.ink);
    for (int i = 0; i < 2; i++) {
      final y = -8.0 + i * 26;
      final p = 0.35 + 0.4 * _w(6, i * 2.0);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(46, y, 50, 9), const Radius.circular(4.5)),
          _pFill(_inkA(0.12)));
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(46, y, 50 * p, 9), const Radius.circular(4.5)),
          _pFill(i == 0 ? _C.amber : _C.green));
      c.drawLine(Offset(46 + 50 * 0.8, y - 3), Offset(46 + 50 * 0.8, y + 12),
          _pStroke(_C.red, 2));
    }
  }

  // Pemain di tengah, tujuh blok bahasa mengelilingi.
  void _rivals(Canvas c) {
    const cols = [
      Color(0xFF2B8DBF),
      Color(0xFFD9503F),
      Color(0xFFE9A93A),
      Color(0xFF6E5FC9),
      Color(0xFF3F9468),
      Color(0xFF8A5A9E),
      Color(0xFF687B8B),
    ];
    const gl = ['A', '字', 'Ñ', 'É', 'ع', 'Я', 'L'];
    final base = 2 * pi * _saw(1);
    for (int i = 0; i < 7; i++) {
      final ang = 2 * pi * i / 7 + base;
      final p = Offset(cos(ang), sin(ang)) * 74;
      c.drawLine(p, Offset.zero, _pStroke(_inkA(0.14), 2));
      final u = _saw(4, i / 7);
      c.drawCircle(Offset.lerp(p, Offset.zero, u)!, 3.5,
          _pFill(cols[i].withValues(alpha: 0.9)));
      c.drawCircle(p, 14, _pFill(cols[i]));
      _pText(c, gl[i], p, 14, Colors.white);
    }
    c.drawCircle(Offset.zero, 24, _pFill(accent));
    c.drawCircle(Offset.zero, 24, _pStroke(Colors.white, 4));
    _pIcon(c, Icons.star_rounded, Offset.zero, 26, Colors.white);
  }

  // Pusat dan tiga sayap.
  void _bases(Canvas c) {
    const hub = Offset(0, -4);
    final wings = [
      hub + Offset(cos(-150 * pi / 180), sin(-150 * pi / 180)) * 78,
      hub + Offset(cos(-30 * pi / 180), sin(-30 * pi / 180)) * 78,
      hub + const Offset(0, 78),
    ];
    for (int i = 0; i < 3; i++) {
      _pDashed(c, hub, wings[i], _pStroke(accent.withValues(alpha: 0.45), 3));
      final u = _saw(4, i / 3);
      c.drawCircle(Offset.lerp(hub, wings[i], u)!, 4, _pFill(accent));
    }
    for (int i = 0; i < 3; i++) {
      c.drawCircle(wings[i], 16, _pFill(Colors.white));
      c.drawCircle(wings[i], 16, _pStroke(accent, 3.5));
      _pIcon(c, Icons.hub_rounded, wings[i], 18, _tone(accent));
    }
    c.drawArc(Rect.fromCircle(center: wings[2], radius: 22), -pi / 2,
        2 * pi * _saw(2), false, _pStroke(_C.amber, 4));
    c.drawCircle(hub, 28, _pFill(accent.withValues(alpha: 0.18 + 0.08 * _w(6))));
    c.drawCircle(hub, 24, _pFill(accent));
    c.drawCircle(hub, 24, _pStroke(Colors.white, 4));
    _pIcon(c, Icons.star_rounded, hub, 28, Colors.white);
  }

  // Kursi parlemen dunia.
  void _council(Canvas c) {
    const ctr = Offset(0, 46);
    const radii = [44.0, 62.0, 80.0];
    const counts = [9, 13, 17];
    for (int r = 0; r < 3; r++) {
      for (int j = 0; j < counts[r]; j++) {
        final f = j / (counts[r] - 1);
        final a = pi + pi * f;
        final o = ctr + Offset(cos(a), sin(a)) * radii[r];
        Color col;
        double sc = 1;
        if (f < 0.42) {
          col = _C.green;
        } else if (f < 0.68) {
          col = _C.amber;
          sc = 1 + 0.22 * _w(12, j * 0.8 + r);
        } else {
          col = _C.red;
        }
        c.drawCircle(o, 6.5 * sc, _pFill(col));
      }
    }
    _pIcon(c, Icons.gavel_rounded, ctr + Offset(0, -6 + 3 * _w(6)), 34, _C.ink);
  }

  // Robot penerjemah dan bar kemajuan.
  void _ai(Canvas c) {
    final p = 0.25 + 0.7 * _saw(3);
    final col = Color.lerp(_C.green, _C.red, p)!;
    c.drawCircle(Offset.zero, 70, _pStroke(_inkA(0.10), 10));
    c.drawArc(Rect.fromCircle(center: Offset.zero, radius: 70), -pi / 2,
        2 * pi * p, false, _pStroke(col, 10));
    _pIcon(c, Icons.smart_toy_rounded, const Offset(0, -6), 84, _C.ink);
    _pText(c, '${(p * 100).round()}%', const Offset(0, 50), 18, col);
    if (p > 0.7 && _w(12) > -0.2) {
      _pIcon(c, Icons.warning_amber_rounded, const Offset(66, -66), 30, _C.red);
    }
  }

  // Tangga fase awal-tengah-akhir.
  void _strategy(Canvas c) {
    const hs = [34.0, 62.0, 90.0];
    final cols = [_C.amber, _C.green, accent];
    const lb = ['AWAL', 'TENGAH', 'AKHIR'];
    for (int i = 0; i < 3; i++) {
      final x = -81 + i * 54.0;
      c.drawRRect(
          RRect.fromRectAndCorners(Rect.fromLTWH(x, 80 - hs[i], 54, hs[i]),
              topLeft: const Radius.circular(8), topRight: const Radius.circular(8)),
          _pFill(cols[i]));
      _pText(c, lb[i], Offset(x + 27, 80 - hs[i] + 13), 9, Colors.white);
    }
    final u = _saw(4);
    final idx = min(2, (u * 3).floor());
    final wx = -75 + u * 150;
    _pIcon(c, Icons.directions_walk_rounded, Offset(wx, 80 - hs[idx] - 15), 26, _C.ink);
    _pIcon(c, Icons.flag_rounded, Offset(58, 80 - 90 - 18 + 3 * _w(12)), 32, accent);
  }

  // Bola lampu.
  void _tips(Canvas c) {
    c.drawCircle(Offset.zero, 56, _pFill(_C.amber.withValues(alpha: 0.15 + 0.08 * _w(6))));
    for (int i = 0; i < 12; i++) {
      final a = 2 * pi * i / 12;
      final l = 8 + 6 * _w(12, i * 0.5);
      final d = Offset(cos(a), sin(a));
      c.drawLine(d * 66, d * (66 + l), _pStroke(_C.amber, 4));
    }
    _pIcon(c, Icons.lightbulb_rounded, Offset.zero, 98, _C.amber);
    _pIcon(c, Icons.auto_awesome_rounded, Offset(-70, -62 + 4 * _w(6)), 20, accent);
    _pIcon(c, Icons.auto_awesome_rounded, Offset(72, 58 - 4 * _w(6)), 16, accent);
  }

  // Disket + panah sinkronisasi.
  void _save(Canvas c) {
    final a = 2 * pi * _saw(2);
    final rect = Rect.fromCircle(center: Offset.zero, radius: 72);
    c.drawCircle(Offset.zero, 72, _pStroke(_inkA(0.08), 8));
    c.drawArc(rect, a, 1.3, false, _pStroke(accent, 8));
    c.drawArc(rect, a + pi, 1.3, false, _pStroke(accent, 8));
    _pIcon(c, Icons.save_rounded, Offset.zero, 92, accent);
    final k = _saw(2);
    if (k > 0.5) {
      _pIcon(c, Icons.check_circle_rounded, const Offset(36, 34), 30, _C.green);
    }
    _pText(c, 'AUTO  •  5 HARI', const Offset(0, 90), 11, _tone(accent));
  }

  // Buku dan huruf yang melayang.
  void _glossary(Canvas c) {
    const gl = ['A', 'Ω', 'Ж', 'あ', '字', '한', 'ب', 'अ'];
    for (int i = 0; i < gl.length; i++) {
      final u = _saw(3, i / gl.length);
      final x = -80 + i * 23.0 + 5 * sin(u * 2 * pi);
      final y = 62 - 130 * u;
      final a = sin(pi * u).clamp(0.0, 1.0).toDouble();
      _pText(c, gl[i], Offset(x, y), 22, accent.withValues(alpha: 0.85 * a));
    }
    _pIcon(c, Icons.menu_book_rounded, Offset(0, 22 + 3 * _w(6)), 104, accent);
  }

  // Globe berputar (menu/tentang).
  void _about(Canvas c) {
    const r = 66.0;
    c.drawCircle(Offset.zero, r * 1.14, _pFill(accent.withValues(alpha: 0.10)));
    c.drawCircle(Offset.zero, r, _pFill(_C.sea));
    final rot = 2 * pi * t.value;
    final lines = _pStroke(_whiteA(0.6), 1.4);
    for (int k = 0; k < 4; k++) {
      final wd = cos(rot + k * pi / 4).abs();
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 2 * r * wd, height: 2 * r), lines);
    }
    for (final y in const [-40.0, -20.0, 0.0, 20.0, 40.0]) {
      final half = sqrt(r * r - y * y);
      c.drawLine(Offset(-half, y), Offset(half, y), lines);
    }
    c.drawCircle(Offset.zero, r, _pStroke(_C.primaryDeep.withValues(alpha: 0.5), 2));
    const pts = [
      (0.5, 0.0), (0.2, 0.9), (-0.3, 1.8), (0.7, 2.6), (-0.6, 3.4),
      (0.1, 4.2), (0.4, 5.0), (-0.2, 5.7),
    ];
    for (final (lat, lon) in pts) {
      final l = lon + rot;
      final z = cos(lat) * cos(l);
      if (z <= 0.05) continue;
      final o = Offset(r * cos(lat) * sin(l), -r * sin(lat));
      c.drawCircle(o, 4.2 * (0.5 + z), _pFill(_whiteA(0.9 * z)));
      c.drawCircle(o, 2.6 * (0.5 + z), _pFill(_C.amber));
    }
    const gl = ['A', 'Ω', 'Ж', 'あ'];
    const pos = [Offset(-82, -70), Offset(82, -62), Offset(-80, 70), Offset(84, 66)];
    for (int i = 0; i < 4; i++) {
      _pText(c, gl[i], pos[i] + Offset(0, 4 * _w(6, i * 1.5)), 24,
          accent.withValues(alpha: 0.5));
    }
  }

  // Aksara: huruf raksasa berganti.
  void _glyph(Canvas c) {
    const gl = ['A', '字', 'あ', 'अ'];
    final idx = (_saw(2) * 4).floor() % 4;
    for (int k = 3; k >= 0; k--) {
      _pText(c, gl[idx], Offset(-30.0 * k, 4 * _w(6)), 120,
          k == 0 ? accent : accent.withValues(alpha: 0.22 / k));
    }
    _pText(c, gl[(idx + 1) % 4], const Offset(70, -66), 26, accent.withValues(alpha: 0.45));
    _pText(c, gl[(idx + 2) % 4], const Offset(66, 70), 26, accent.withValues(alpha: 0.45));
  }

  // Fonologi: tiga gelombang suara.
  void _wave(Canvas c) {
    const amps = [10.0, 15.0, 20.0];
    const frs = [1.0, 2.0, 3.5];
    const offs = [-34.0, 0.0, 34.0];
    final ph = 2 * pi * t.value * 12;
    for (int l = 0; l < 3; l++) {
      final p = Path();
      for (double x = -92; x <= 92; x += 4) {
        final y = offs[l] + amps[l] * sin(x * frs[l] * pi / 90 + ph + l);
        x == -92 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      c.drawPath(p, _pStroke(accent.withValues(alpha: [0.95, 0.6, 0.35][l]), 6));
    }
    _pIcon(c, Icons.record_voice_over_rounded, const Offset(0, -70), 26, _tone(accent));
  }

  // Kesulitan: tiga api.
  void _flame(Canvas c) {
    const sizes = [46.0, 64.0, 84.0];
    final cols = [_C.amber, _C.primary, _C.red];
    for (int i = 0; i < 3; i++) {
      final x = -58 + i * 58.0;
      final bob = 3 * _w(6, i * 1.3);
      _pIcon(c, Icons.local_fire_department_rounded,
          Offset(x, 74 - sizes[i] / 2 + bob), sizes[i], cols[i]);
    }
    c.drawLine(const Offset(-92, 78), const Offset(92, 78), _pStroke(_inkA(0.18), 3));
  }

  @override
  bool shouldRepaint(covariant _ObjPainter old) =>
      old.kind != kind || old.accent != accent;
}

/// Pola glif latar belakang.
class _GlyphPatternPainter extends CustomPainter {
  final Color color;
  const _GlyphPatternPainter(this.color);

  static const List<String> _g = [
    'A', 'Ω', 'Ж', 'ß', 'ñ', 'ç', 'あ', '字', '한', 'ب', 'अ', 'Ø', 'ł', 'ж',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 120.0;
    final cols = (size.width / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;
    final r = Random(9);
    int k = 0;
    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < cols; x++) {
        final jx = (r.nextDouble() - 0.5) * 50;
        final jy = (r.nextDouble() - 0.5) * 50;
        final s = 0.8 + r.nextDouble() * 0.9;
        final rot = (r.nextDouble() - 0.5) * 0.6;
        if ((x + y) % 2 == 0) {
          k++;
          continue;
        }
        final tp = TextPainter(
          text: TextSpan(
            text: _g[k % _g.length],
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: 0.09),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas.save();
        canvas.translate(x * cell + cell / 2 + jx, y * cell + cell / 2 + jy);
        canvas.rotate(rot);
        canvas.scale(s);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
        tp.dispose();
        k++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPatternPainter old) => old.color != color;
}

// ─────────────────────────────────────────────────────────────────────────────
//  ISI PANDUAN (dari README.md)
// ─────────────────────────────────────────────────────────────────────────────

const List<_Chapter> _chapters = [
  _Chapter(
    kicker: 'BAB 1',
    title: 'Tujuan Permainan',
    subtitle: 'Sebarkan bahasa sebelum AI selesai',
    icon: Icons.flag_rounded,
    accent: Color(0xFF2B8DBF),
    art: _Art.goal,
    rows: [
      (Icons.public_rounded, 'Menang bila 65% penduduk dunia fasih atau berbahasa ibu bahasamu.'),
      (Icons.flag_rounded, 'Atau rebut 4 dari 5 adidaya (fasih ≥ 45%) dan fasih dunia mencapai 40%.'),
      (Icons.smart_toy_rounded, 'Kalah bila riset AI penerjemah mencapai 100%.'),
      (Icons.hourglass_bottom_rounded, 'Kalah bila 30 hari tanpa satu pun penutur.'),
    ],
    body: [
      _P('Di gim ini kamu merancang sebuah bahasa buatan lalu menyebarkannya ke seluruh dunia, sambil menghadapi bahasa-bahasa besar yang tidak mau mengalah, warga yang protes, dan AI penerjemah yang terus berkembang.'),
      _H('Menang bila salah satu syarat tercapai'),
      _L([
        '**65% penduduk dunia** fasih atau berbahasa ibu bahasamu, atau',
        '**4 dari 5 negara adidaya** (AS, Tiongkok, Inggris, Prancis, Rusia) sudah “direbut” (fasih ≥ 45%) **dan** fasih dunia sudah mencapai 40%.',
      ]),
      _H('Kalah bila salah satu terjadi'),
      _L([
        '**Riset AI penerjemah mencapai 100%.** Kalau mesin bisa menerjemahkan semua bahasa dengan mudah, bahasamu kehilangan alasan untuk dipelajari.',
        '**Bahasamu lenyap.** Setelah 30 hari, tidak ada satu pun penutur di dunia.',
      ]),
      _N('Singkatnya, kamu berlomba menyebarkan bahasa **sebelum AI selesai**.'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 2',
    title: 'Tingkat Penutur',
    subtitle: 'Dari belum terpapar hingga penutur asli',
    icon: Icons.groups_rounded,
    accent: Color(0xFF3F9468),
    art: _Art.tiers,
    rows: [
      (Icons.person_outline_rounded, 'Belum terpapar → Pemula (L2) → Fasih → Penutur asli (L1).'),
      (Icons.check_circle_rounded, 'Hanya Fasih dan Penutur asli yang dihitung untuk menang.'),
      (Icons.memory_rounded, 'Pemula cepat lupa, jadi ubahlah mereka menjadi fasih.'),
    ],
    body: [
      _P('Penduduk tiap negara dibagi menjadi empat kelompok.'),
      _T(['Tingkat', 'Artinya', 'Dihitung untuk menang?'], [
        ['Belum terpapar', 'Belum kenal bahasamu', 'Tidak'],
        ['Pemula (L2)', 'Baru kenal, cepat lupa', 'Tidak'],
        ['Fasih', 'Lancar berbicara', 'Ya'],
        ['Penutur asli (L1)', 'Dipakai di rumah, diwariskan ke anak', 'Ya'],
      ]),
      _N('Alurnya: **Belum terpapar → Pemula → Fasih → Penutur asli.** Jangan hanya mengejar jumlah orang yang “pernah dengar”. Yang menentukan kemenangan adalah orang yang **fasih dan berbahasa ibu**.'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 3',
    title: 'Persiapan Kampanye',
    subtitle: 'Lima langkah sebelum bermain',
    icon: Icons.tune_rounded,
    accent: Color(0xFFC95C86),
    art: _Art.setup,
    rows: [
      (Icons.speed_rounded, 'Kesulitan: Santai, Normal, atau Puris Ekstrem.'),
      (Icons.flag_rounded, 'Nama & doktrin: gaya dasar penyebaranmu.'),
      (Icons.translate_rounded, 'Aksara, fonologi, dan rumpun bahasa asal.'),
      (Icons.rocket_launch_rounded, 'Akhiri dengan MASUK KE PETA DUNIA.'),
    ],
    body: [
      _P('Semua pilihan bisa digeser naik-turun atau diketuk titik di pinggir layar.'),
      _H('Langkah 1: Kesulitan'),
      _T(['Level', 'Rasanya'], [
        ['Santai', 'Dunia ramah. Krisis nyaris tidak ada, CIP melimpah, teknologi lebih murah. Cocok untuk belajar.'],
        ['Normal', 'Tekanan datang bertahap seiring kamu tumbuh.'],
        ['Puris Ekstrem', 'Warga sangat nasionalis, krisis sering, lawan menyerang keras sejak awal, AI ngebut. Untuk yang sudah mahir.'],
      ]),
      _H('Langkah 2: Nama & Doktrin'),
      _P('Ketuk kotak nama di pojok kanan atas untuk memberi nama bahasamu. Lalu pilih **doktrin**, yaitu gaya dasar penyebaranmu.'),
      _T(['Doktrin', 'Kekuatan', 'Kelemahan'], [
        ['Pidgin Niaga', 'Cepat menular lewat pelabuhan, ancaman dunia naik lebih lambat', 'Sulit menembus negara maju, rawan pecah dialek'],
        ['Bahasa Kitab', 'Penutur fasih tidak pernah lupa dan kebal pecah dialek', 'Awal penyebaran lambat'],
        ['Gelombang Pop', 'Viral sangat cepat, banyak gelembung CIP', 'Pemula cepat bosan bila tidak dibakukan'],
        ['Teknokrat', 'Menembus negara maju tanpa syarat, riset AI melambat', 'Sulit tumbuh di negara kurang digital'],
        ['Dekrit Imperial', 'Modal awal besar, dekrit dan lobi lebih murah', 'Dunia cepat waspada, efek teknologi menaikkan ancaman lebih besar'],
      ]),
      _N('**Saran pemula:** Pidgin Niaga atau Gelombang Pop terasa paling mudah.'),
      _H('Langkah 3: Sistem Aksara'),
      _L([
        '**Alfabet Fonemis**: mudah diketik dan cepat viral, tapi lebih rawan pecah dialek.',
        '**Abugida / Silabis**: seimbang antara daya tular dan prestise.',
        '**Logografis**: sangat berprestise dan tahan pecah dialek, tapi lebih lambat menular.',
      ]),
      _H('Langkah 4: Fonologi'),
      _L([
        '**Isolatif Non-Tonal**: daya tular tinggi, sedikit dominasi.',
        '**Aglutinatif Harmonis**: prestise naik, risiko dialek turun.',
        '**Tonal Melodis**: dominasi bahasa ibu kuat, daya tular sedikit turun.',
      ]),
      _H('Langkah 5: Rumpun Bahasa'),
      _P('Pilih rumpun asalmu. Peta akan memperbesar wilayah rumpun itu. Makin dekat rumpunmu dengan bahasa setempat, makin mudah bahasamu diterima di sana.'),
      _P('Setelah itu tekan **MASUK KE PETA DUNIA**.'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 4',
    title: 'Mulai Bermain',
    subtitle: 'Titik mula, layar utama, dan waktu',
    icon: Icons.play_circle_rounded,
    accent: Color(0xFF3F9468),
    art: _Art.play,
    rows: [
      (Icons.touch_app_rounded, 'Gim mulai dalam keadaan belum berjalan. Ketuk satu negara sebagai Pusat.'),
      (Icons.anchor_rounded, 'Pilih negara dengan pelabuhan, bandara, dan banyak tetangga darat.'),
      (Icons.pause_circle_rounded, 'Jeda kapan saja untuk berpikir. Satu tick = satu hari.'),
    ],
    body: [
      _H('Memilih titik mula'),
      _P('Gim dimulai dalam keadaan **belum berjalan**. Ketuk satu negara di peta lalu konfirmasi. Itulah **Pusat** bahasamu dan pilihan ini tidak bisa diubah selama kampanye. Di sana langsung ada beberapa ribu penutur awal.'),
      _N('**Tips:** pilih negara yang punya **pelabuhan dan bandara**, banyak tetangga darat, dan tidak terlalu nasionalis. Pulau terpencil tanpa tetangga akan sulit menyebar.'),
      _H('Mengenal layar utama'),
      _T(['Posisi', 'Isinya'], [
        ['Kiri atas', 'Menu utama, Peringkat, Dewan Politik, saklar auto-collect gelembung kuning, dan pemilih mode peta'],
        ['Kanan atas', 'Lencana krisis (bila ada), tanggal, tombol jeda / 1x / 2x-4x'],
        ['Bawah', 'Chip CIP (membuka pohon teknologi), chip negara, dua lingkaran indikator, dan berita berjalan'],
      ]),
      _L([
        '**Lingkaran globe**: kemajuan menuju kemenangan (penuh = 65% dunia fasih).',
        '**Lingkaran robot**: kemajuan riset AI. Kalau mendekati penuh, lingkaran berkedip. Itu tanda bahaya.',
        'Ketuk lingkaran mana pun untuk melihat rincian.',
      ]),
      _H('Kecepatan waktu'),
      _P('Setiap tick adalah satu hari. Pakai tombol **jeda**, **1x**, atau **2x/4x**. Simulasi juga otomatis berhenti saat kamu membuka pohon teknologi atau muncul keputusan penting.'),
      _H('Mode peta'),
      _L([
        '**Sebaran**: seberapa merah negara karena bahasamu.',
        '**Rumpun**: kedekatan rumpun bahasa.',
        '**Blok**: blok bahasa dunia (Inggris, Mandarin, dsb).',
        '**Purisme**: seberapa keras warga menolak.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 5',
    title: 'CIP: Mata Uang Kamu',
    subtitle: 'Cultural Influence Points',
    icon: Icons.bubble_chart_rounded,
    accent: Color(0xFFCF8A1E),
    art: _Art.cip,
    rows: [
      (Icons.touch_app_rounded, 'Ketuk gelembung di peta, cara utama mendapat CIP.'),
      (Icons.emoji_events_rounded, 'Pencapaian negara dan kemenangan sidang juga memberi CIP.'),
      (Icons.timer_rounded, 'Gelembung hilang sendiri, jadi ketuk cepat.'),
    ],
    body: [
      _P('**CIP** (Cultural Influence Points) dipakai untuk hampir semuanya: teknologi, kampanye, sayap, landmark, lobi.'),
      _H('Cara mendapatkannya'),
      _L([
        '**Gelembung di peta**: ketuk untuk mengambil CIP (cara utama).',
        '**Pencapaian negara**: negara baru yang terjangkau, ambang kefasihan tercapai, dan sebagainya.',
        '**Memenangkan sidang** di Dewan Politik.',
        'Pada level Santai, ada **hibah berkala**.',
      ]),
      _H('Arti warna gelembung'),
      _T(['Gelembung', 'Artinya', 'Kalau diketuk'], [
        ['Kuning (tren)', 'Kabar baik: jangkauan baru atau ambang tercapai', '+CIP'],
        ['Merah (purisme)', 'Gerakan penolak bahasa muncul', '+CIP dan purisme negara itu turun sedikit'],
        ['Ungu (dialek)', 'Dialek mulai bergeser', '+CIP dan risiko pecah dialek turun'],
        ['Oranye (serangan lawan)', 'Blok bahasa lain menyerang', '+CIP'],
        ['Hijau', 'Titik mula', '+CIP'],
      ]),
      _N('Gelembung **hilang sendiri** setelah beberapa detik. Fitur **auto-collect** (ikon bintang di kiri atas) mengambil semua gelembung kuning otomatis, dengan hadiah sedikit lebih kecil. Gelembung merah, ungu, dan oranye tetap harus kamu ketuk sendiri.'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 6',
    title: 'Empat Kekuatan Bahasamu',
    subtitle: 'Mesin dari seluruh gim',
    icon: Icons.bolt_rounded,
    accent: Color(0xFF1F9A8E),
    art: _Art.powers,
    rows: [
      (Icons.bolt_rounded, 'Daya Tular: kecepatan menular ke negara dan orang baru.'),
      (Icons.workspace_premium_rounded, 'Prestise: atap penyebaran dan syarat teknologi tinggi.'),
      (Icons.home_rounded, 'Dominasi L1: fasih menjadi penutur asli.'),
      (Icons.call_split_rounded, 'Risiko Kreol: harus rendah.'),
    ],
    body: [
      _P('Di pohon teknologi, kamu melihat empat meter. Ini mesin dari seluruh gim.'),
      _T(['Meter', 'Pengaruhnya', 'Baik bila'], [
        ['Daya Tular', 'Seberapa cepat bahasa menular ke negara baru dan orang baru', 'Tinggi'],
        ['Prestise', 'Atap penyebaran, daya tarik, dan syarat membuka teknologi tinggi', 'Tinggi'],
        ['Dominasi L1', 'Seberapa cepat penutur fasih menjadi penutur asli', 'Tinggi'],
        ['Risiko Kreol', 'Peluang bahasa pecah menjadi dialek liar di negara tertentu', 'Rendah'],
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 7',
    title: 'Pohon Teknologi',
    subtitle: '4 tab, masing-masing 8 simpul',
    icon: Icons.account_tree_rounded,
    accent: Color(0xFFB4559A),
    art: _Art.tech,
    rows: [
      (Icons.touch_app_rounded, 'Ketuk chip CIP di bawah untuk membuka pohon teknologi.'),
      (Icons.lock_open_rounded, 'Simpul berdenyut berarti siap dikembangkan.'),
      (Icons.undo_rounded, 'Cabut mengembalikan setengah CIP dan efeknya.'),
    ],
    body: [
      _P('Ketuk chip **CIP** di bawah untuk membuka. Ada **4 tab**, masing-masing 8 simpul:'),
      _L([
        '**Linguistik**: aturan bahasa itu sendiri (ejaan, tata bahasa, kosakata).',
        '**Media & Vektor**: meme, musik, film, gim, komik.',
        '**Institusi Global**: universitas, penerbangan, bank, sekolah, PBB.',
        '**Sosiokultural**: sapaan egaliter, dongeng lokal, pariwisata, pernikahan campuran.',
      ]),
      _H('Cara kerja'),
      _L([
        'Ketuk simpul untuk melihat detail di kartu kanan.',
        'Garis di bawah menampilkan **pratinjau** efeknya pada keempat meter. Hijau berarti baik, merah berarti buruk.',
        'Tiap simpul punya **prasyarat** (simpul sebelumnya) dan syarat **prestise minimum**.',
        '**Biaya naik** setiap kali kamu membuka teknologi baru.',
        'Tombol **Cabut** mengembalikan **setengah CIP** dan efeknya. Syaratnya tidak ada teknologi lanjutan yang bergantung padanya, dan simpul terakhir (Protokol PBB) tidak bisa dicabut.',
        'Simpul yang **berdenyut** berarti siap dikembangkan.',
      ]),
      _H('Teknologi kunci yang membuka akses'),
      _L([
        '**Jaringan Fansub & VPN** → membuka negara berfirewall (Tiongkok, Rusia, Iran, Kazakhstan).',
        '**Indeks Jurnal Sains** dan **Sintaks Pemrograman & Korpus AI** → membuka negara maju Tier-1 sekaligus memperlambat riset AI.',
        '**Piagam Koeksistensi Bahasa Daerah** → menurunkan boikot nasionalis.',
        '**Protokol Tunggal Diplomasi PBB** → membuka atap adopsi 100% (kecuali negara sedang embargo).',
      ]),
      _N('**Strategi umum:** mulai dari teknologi murah di tiap tab, lalu fokus pada jalur yang menyelesaikan masalahmu saat itu.'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 8',
    title: 'Cara Bahasa Menyebar',
    subtitle: 'Darat, laut, dan udara',
    icon: Icons.alt_route_rounded,
    accent: Color(0xFF2B8DBF),
    art: _Art.spread,
    rows: [
      (Icons.train_rounded, 'Darat (kereta): negara bertetangga.'),
      (Icons.directions_boat_rounded, 'Laut (kapal): negara punya pelabuhan besar.'),
      (Icons.flight_rounded, 'Udara (pesawat): bandara besar dan prestise ≥ 18.'),
    ],
    body: [
      _P('Bahasamu menular lewat tiga jalur. Penyebaran digambarkan sebagai panah dan kendaraan di peta. Negara yang **terisolasi** (tanpa tetangga, pelabuhan, atau bandara) paling sulit dijangkau.'),
      _T(['Jalur', 'Syarat'], [
        ['Darat (kereta)', 'Negara bertetangga'],
        ['Laut (kapal)', 'Negara punya pelabuhan besar'],
        ['Udara (pesawat)', 'Negara punya bandara besar, prestise ≥ 18'],
      ]),
      _H('Hambatan penyebaran'),
      _L([
        '**Firewall digital**: Tiongkok, Rusia, Iran, Kazakhstan butuh teknologi VPN dulu.',
        '**Ekonomi Tier-1** (negara sangat kaya seperti AS, Jerman, Jepang): atap adopsinya sangat rendah sampai kamu punya teknologi akses Tier-1 atau doktrin Teknokrat.',
        '**Embargo**: bila perbatasan tertutup, penyebaran nyaris berhenti.',
        '**Atap adopsi**: tiap negara punya batas maksimal. Naikkan dengan **prestise tinggi**, **keterbukaan budaya**, dan **landmark**.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 9',
    title: 'Reaksi Warga & Krisis',
    subtitle: 'Makin populer, makin keras penolakannya',
    icon: Icons.warning_amber_rounded,
    accent: Color(0xFFD9503F),
    art: _Art.crisis,
    rows: [
      (Icons.account_balance_rounded, 'Tiga tahap reaksi: debat, proteksi, darurat identitas.'),
      (Icons.change_history_rounded, 'Negara berkrisis ditandai belah ketupat merah di peta.'),
      (Icons.medical_services_rounded, 'Krisis mereda sendiri atau dipadamkan dengan 6 CIP.'),
    ],
    body: [
      _P('Makin banyak warga memakai bahasamu, makin keras reaksi penolakannya.'),
      _T(['Tahap', 'Kapan (Normal)', 'Yang terjadi'], [
        ['1. Debat Parlemen', 'Adopsi sekitar 16%', 'Politisi mulai bersuara, purisme naik'],
        ['2. Proteksi & Kuota', 'Adopsi sekitar 36%', 'Pemerintah memajaki media asing, sebagian pemula hilang, bisa muncul krisis'],
        ['3. Darurat Identitas', 'Fasih sekitar 62%', 'Muncul keputusan sulit'],
      ]),
      _H('Jenis krisis'),
      _L([
        '**Boikot Nasionalis**: pertumbuhan anjlok dan penutur terus berkurang.',
        '**Sensor Algoritma**: platform digital memblokir bahasamu.',
        '**Mutasi Pijin Liar**: bahasa melenceng cepat menjadi dialek terpisah.',
        '**Intervensi Blok Asing**: blok lawan mensubsidi kursus tandingan.',
        '**Pemberontakan Sekolah Bawah Tanah**: akibat pemaksaan yang kelewatan.',
      ]),
      _P('Negara berkrisis ditandai **belah ketupat merah** di peta, dan lencana krisis berdenyut di pojok kanan atas. Ketuk lencana itu untuk langsung melihat negaranya. Krisis berlangsung beberapa pekan lalu mereda sendiri, atau bisa dipadamkan dengan **6 CIP** dari dasbor negara.'),
      _H('Keputusan sulit'),
      _P('Kadang gim berhenti sendiri dan menampilkan **kartu keputusan** dengan beberapa pilihan (huruf A, B, dst). Baca efek dan biaya CIP-nya dengan teliti.'),
      _N('Pilihan yang “gratis” biasanya punya harga tersembunyi, misalnya ancaman dunia naik atau boikot. Pilihan berlabel **+CIP** justru memberimu CIP, tetapi ada imbalannya (misalnya AI maju).', warn: true),
    ],
  ),
  _Chapter(
    kicker: 'BAB 10',
    title: 'Dasbor Negara',
    subtitle: 'Data dan operasi per negara',
    icon: Icons.dashboard_rounded,
    accent: Color(0xFF6E5FC9),
    art: _Art.country,
    rows: [
      (Icons.donut_large_rounded, 'Tab data: Penutur, Dinamika, Struktur, Sejarah, Lawan.'),
      (Icons.campaign_rounded, 'Tab Operasi menghabiskan CIP, satu kampanye per negara.'),
      (Icons.gavel_rounded, 'Dekrit Paksa: obat keras, pakai sebentar saja.'),
    ],
    body: [
      _P('Ketuk negara di peta lalu ketuk chip nama negara di bawah untuk membuka dasbornya.'),
      _H('Tab data'),
      _L([
        '**Penutur**: diagram donat kelompok penutur.',
        '**Dinamika**: bilah paparan dan kefasihan (dengan penanda atap), tekanan pesaing, gejolak bawah tanah, purisme, dan divergensi kreol.',
        '**Struktur**: radar profil negara (digital, ekonomi, kohesi, keterbukaan, purisme, dominasi lawan).',
        '**Sejarah**: grafik perkembangan dunia. Sentuh grafik untuk melihat angka.',
        '**Lawan**: kartu Perebutan Bahasa, yaitu siapa yang unggul di negara itu.',
      ]),
      _H('Tab Operasi (menghabiskan CIP)'),
      _T(['Operasi', 'Biaya', 'Durasi', 'Fungsinya'], [
        ['Ekspedisi Media', '8 CIP', '25 hari', 'Mendorong penutur baru setiap hari secara damai'],
        ['Diplomasi Parlemen', '10 CIP', '30 hari', 'Menurunkan purisme dan gejolak, membuka embargo'],
        ['Sertifikasi Baku', '7 CIP', '25 hari', 'Mengubah pemula menjadi fasih, mencegah dialek liar'],
        ['Sabotase Server AI', '15 CIP', '35 hari', 'Memundurkan riset AI global 7%'],
        ['Dekrit Asimilasi Paksa', '9 CIP', 'Tanpa batas', 'Penutur fasih melonjak menjadi penutur asli'],
        ['Padamkan Krisis', '6 CIP', 'Seketika', 'Hanya muncul bila ada krisis'],
      ]),
      _P('Satu negara hanya bisa menjalankan **satu kampanye** pada satu waktu.'),
      _H('Peringatan tentang Dekrit Paksa'),
      _P('Dekrit membuat penutur asli melonjak dan atap adopsi jebol, tetapi:'),
      _L([
        '**Gejolak bawah tanah** terus naik. Kalau mencapai 100%, meletuslah **pemberontakan** yang menghancurkan banyak penutur dan menutup perbatasan.',
        '**Ancaman dunia** naik, prestise turun.',
        'Setelah dicabut ada **jeda sekitar 25 hari** sebelum bisa dipasang lagi.',
      ]),
      _N('Pakai dekrit seperti obat keras: sebentar saja, lalu cabut sebelum gejolak penuh.', warn: true),
    ],
  ),
  _Chapter(
    kicker: 'BAB 11',
    title: 'Bahasa Pesaing',
    subtitle: 'Tujuh blok bahasa yang hidup',
    icon: Icons.public_rounded,
    accent: Color(0xFFC95C86),
    art: _Art.rivals,
    rows: [
      (Icons.language_rounded, 'Inggris, Mandarin, Spanyol-Portugis, Prancis, Arab, Rusia, dan bahasa lokal.'),
      (Icons.shield_rounded, 'Mereka menekan penuturmu dan menyerang balik bila ancaman dunia tinggi.'),
      (Icons.emoji_events_rounded, 'Cek posisimu lewat ikon piala (Peringkat).'),
    ],
    body: [
      _P('Kamu tidak sendirian. Ada tujuh blok bahasa yang **hidup**: Inggris, Mandarin, Spanyol-Portugis, Prancis, Arab, Rusia, dan bahasa lokal. Mereka:'),
      _L([
        '**Berkembang sendiri** dan bisa sedang **viral**.',
        '**Menyebar** ke tetangga, pelabuhan, dan bandara.',
        '**Punya pusat dan sayap** sendiri (ikon bintang dan hub di peta).',
        '**Menekan penuturmu** setiap hari di negara tempat mereka kuat.',
        '**Menyerang balik** bila ancaman dunia sudah tinggi (setelah masa tenang awal), dengan panah berwarna ungu atau warna blok.',
      ]),
      _P('Kamu bisa melihat posisimu lewat ikon **piala** (Peringkat). Ingat, peringkat hanya menghitung penutur **fasih dan asli**.'),
      _H('Cara melawan'),
      _L([
        'Naikkan **kefasihan** di negara itu. Makin banyak warga fasih bahasamu, makin luruh bahasa lawan di sana.',
        '**Rebut pusat lawan**: bila kefasihan di negara pusat mereka mencapai ≥ 45%, pusat itu melemah.',
        'Jaga **ancaman dunia** tetap rendah. Itu pemicu serangan balik.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 12',
    title: 'Pangkalan: Pusat & Sayap',
    subtitle: 'Maksimal tiga sayap',
    icon: Icons.hub_rounded,
    accent: Color(0xFF1F9A8E),
    art: _Art.bases,
    rows: [
      (Icons.star_rounded, 'Pusat: negara asal. Penyebaran dari sana lebih cepat.'),
      (Icons.hub_rounded, 'Sayap: pangkalan tambahan, maksimal 3, di kawasan jauh.'),
      (Icons.pan_tool_rounded, 'Tahan tombol sayap, seret ke negara hijau, lalu lepaskan.'),
    ],
    body: [
      _L([
        '**Pusat** adalah negara asalmu. Penyebaran dari sana lebih cepat dan tekanan lawan lebih kecil.',
        '**Sayap** adalah pangkalan tambahan, maksimal **3**, yang memperkuat penyebaran di kawasan jauh.',
      ]),
      _H('Cara membangun sayap'),
      _P('**Tahan** tombol sayap (ikon jaringan, kiri atas), tunggu cincinnya terisi, lalu **seret** ke negara sasaran. Negara akan menyala **hijau** (layak) atau **merah** (belum layak) beserta alasannya. **Lepaskan** di atas negara hijau untuk membangunnya. Ketuk sekali saja untuk melihat info singkat.'),
      _H('Syarat negara sasaran'),
      _L([
        'Adopsi ≥ 75%, kefasihan ≥ 35%.',
        'Prestise global ≥ 30.',
        'Berada di kawasan makro yang **berbeda** dari pusat dan sayap lainnya.',
        'Tidak sedang krisis atau embargo.',
        'CIP cukup (biaya naik tiap sayap: 30, 45, 65).',
      ]),
      _N('**Risiko:** warga setempat sedikit lebih nasionalis setelah sayap berdiri, ancaman dunia naik sedikit, dan ada biaya pemeliharaan berkala. Kalau adopsi di bawah 40%, sayap **runtuh** dan prestise turun 4.', warn: true),
    ],
  ),
  _Chapter(
    kicker: 'BAB 13',
    title: 'Dewan Politik Bangsa-Bangsa',
    subtitle: 'Sidang, P5, kaukus, dan landmark',
    icon: Icons.account_balance_rounded,
    accent: Color(0xFFCF8A1E),
    art: _Art.council,
    rows: [
      (Icons.lock_open_rounded, 'Terbuka otomatis saat paparan dunia 12%, atau fasih ≥ 25% di 3 negara.'),
      (Icons.how_to_vote_rounded, 'Menang sidang: dapat CIP dan prestise. Kalah: sanksi.'),
      (Icons.location_city_rounded, 'Delapan landmark kawasan dengan efek besar.'),
    ],
    body: [
      _P('Pintu dewan **terbuka otomatis** saat paparan dunia mencapai 12%, atau kefasihan ≥ 25% di 3 negara. Ikon gembok di kiri atas akan berubah menjadi ikon dewan.'),
      _H('Empat tab'),
      _L([
        '**Sidang**: kursi parlemen dunia dan resolusi yang sedang dipungut suara. Hijau = sekutu, kuning = goyah, merah = oposisi.',
        '**Kursi P5**: lima adidaya pemegang veto. Dikuasai kefasihan atau dilobi.',
        '**Kaukus**: lobi negara satu per satu (**5 CIP**). Negara non-sekutu berubah jadi sekutu dan embargonya dibuka.',
        '**Landmark**: delapan bangunan kawasan.',
      ]),
      _P('Saat hari pemungutan tiba, kamu **menang** bila jumlah sekutu cukup besar dibanding oposisi. Menang memberi **CIP dan prestise**, kalah berarti **sanksi** (penutur pemula di negara oposisi berkurang dan AI maju). **Jamuan Diplomasi** (12 CIP) menarik hingga 3 negara ke kubu sekutu dan menurunkan ancaman.'),
      _H('Siapa yang menjadi sekutu?'),
      _L([
        'Negara menjadi **sekutu** bila **kefasihannya ≥ 38%** atau sudah **dilobi**.',
        'Negara menjadi **oposisi** bila sedang krisis, embargo, atau sangat nasionalis di tengah ancaman tinggi.',
      ]),
      _H('Landmark kawasan'),
      _T(['Kawasan', 'Efek singkat'], [
        ['Asia Tenggara & Oseania', 'Atap adopsi +25%, penutur tidak mudah lupa'],
        ['Asia Timur', 'Menembus firewall, riset AI mundur 8%'],
        ['Timur Tengah & Afrika Utara', 'Purisme turun, boikot dicegah'],
        ['Afrika Sub-Sahara', 'Pertumbuhan penutur berlipat, dialek liar diredam'],
        ['Eropa Barat & Utara', 'Membuka atap negara maju Tier-1'],
        ['Benua Amerika', '+10 prestise, penutur asli lebih cepat'],
      ]),
      _N('**Syarat membangun:** rata-rata kefasihan di kawasan itu minimal **20%** dan CIP cukup (15 sampai 20).'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 14',
    title: 'Lawan Terbesarmu: Riset AI',
    subtitle: 'Bar robot yang selalu naik',
    icon: Icons.smart_toy_rounded,
    accent: Color(0xFFD9503F),
    art: _Art.ai,
    rows: [
      (Icons.trending_up_rounded, 'Selalu naik, makin cepat bila ancaman dunia tinggi.'),
      (Icons.science_rounded, 'Perlambat dengan teknologi institusi dan doktrin Teknokrat.'),
      (Icons.undo_rounded, 'Mundurkan dengan Sabotase, sidang, dan landmark Asia Timur.'),
    ],
    body: [
      _P('Bar robot di bawah menunjukkan seberapa dekat AI penerjemah mengancam. Bar ini selalu naik, dan makin cepat bila **ancaman dunia** tinggi.'),
      _H('Cara memperlambat atau memundurkannya'),
      _L([
        'Teknologi institusi (Jurnal Sains, Korpus AI).',
        '**Sabotase Server AI** (15 CIP, mundur 7%).',
        'Menang sidang di dewan (mundur 6%).',
        'Landmark Asia Timur (mundur 8%).',
        'Menolak tawaran data AI di keputusan sulit.',
        'Doktrin Teknokrat (lebih lambat).',
      ]),
      _H('Cara menjaga ancaman dunia tetap rendah'),
      _P('Jangan terlalu sering memakai dekrit paksa, jangan buru-buru membangun banyak sayap, dan manfaatkan Diplomasi Parlemen serta Jamuan.'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 15',
    title: 'Strategi Langkah demi Langkah',
    subtitle: 'Fase awal, tengah, dan akhir',
    icon: Icons.stairs_rounded,
    accent: Color(0xFF3F9468),
    art: _Art.strategy,
    rows: [
      (Icons.looks_one_rounded, 'Awal: ketuk gelembung, buka teknologi murah, Ekspedisi Media.'),
      (Icons.looks_two_rounded, 'Tengah: VPN, jalur Institusi, sayap pertama, lobi dewan.'),
      (Icons.looks_3_rounded, 'Akhir: rebut adidaya, landmark, Protokol PBB.'),
    ],
    body: [
      _H('Fase awal (bulan-bulan pertama)'),
      _L([
        'Pilih negara asal yang baik (pelabuhan, bandara, tetangga).',
        '**Ketuk gelembung** secepatnya. Tidak ada kegiatan lain yang lebih bernilai.',
        'Buka **teknologi murah** di tiap tab (mulai dari Ortografi Fonemis Transparan dan Algoritma Meme).',
        'Gunakan **Ekspedisi Media** di negara tetangga yang terbuka.',
      ]),
      _H('Fase tengah'),
      _L([
        'Raih **Jaringan Fansub** untuk membuka Asia dan Rusia.',
        'Buka jalur **Institusi** untuk akses negara maju dan memperlambat AI.',
        'Bangun **sayap** pertama di kawasan lain.',
        'Setelah dewan terbuka, **lobi** negara goyah dan siapkan suara untuk sidang.',
        'Jaga prestise. Itu penentu atap dan teknologi tinggi.',
      ]),
      _H('Fase akhir'),
      _L([
        'Rebut adidaya satu per satu (target kefasihan ≥ 45%).',
        'Bangun **landmark** di kawasan yang rata-rata kefasihannya sudah ≥ 20%.',
        'Buka **Protokol Tunggal PBB** untuk menembus atap.',
        'Pantau bar AI. Bila terlalu tinggi, prioritaskan sabotase dan kemenangan sidang.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 16',
    title: 'Tips Cepat',
    subtitle: 'Kebiasaan pemain yang menang',
    icon: Icons.lightbulb_rounded,
    accent: Color(0xFFCF8A1E),
    art: _Art.tips,
    rows: [
      (Icons.pause_rounded, 'Jeda tidak menghabiskan apa-apa.'),
      (Icons.record_voice_over_rounded, 'Kefasihan lebih penting daripada paparan.'),
      (Icons.savings_rounded, 'Jangan menumpuk CIP.'),
      (Icons.medical_information_rounded, 'Baca diagnosis di header dasbor negara.'),
    ],
    body: [
      _L([
        '**Jeda tidak menghabiskan apa-apa.** Pakai sesering mungkin untuk berpikir.',
        '**Kefasihan lebih penting daripada paparan.** Pemula mudah lupa, jadi ubah mereka menjadi fasih lewat Sertifikasi Baku dan teknologi kefasihan.',
        '**Jangan menumpuk CIP.** CIP yang menganggur tidak menghasilkan apa-apa.',
        '**Lihat diagnosis di header dasbor negara.** Teks seperti “Mentok Atap Prestise” memberi tahu persis apa yang menahan negara itu.',
        '**Pantau berita berjalan di bawah.** Ketuk untuk membaca daftar lengkapnya.',
        '**Satu masalah, satu solusi.** Boikot butuh Diplomasi Parlemen, dialek liar butuh Sertifikasi Baku, firewall butuh teknologi VPN.',
        '**Hati-hati dengan solusi “gratis”.** Dekrit paksa dan pilihan keputusan tanpa CIP biasanya mahal dalam bentuk lain.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 17',
    title: 'Menyimpan & Melanjutkan',
    subtitle: 'Auto-save tiap 5 hari',
    icon: Icons.save_rounded,
    accent: Color(0xFF2B8DBF),
    art: _Art.save,
    rows: [
      (Icons.autorenew_rounded, 'Gim menyimpan otomatis tiap 5 hari.'),
      (Icons.home_rounded, 'Tombol Menu utama menjeda dan menyimpan sebelum keluar.'),
      (Icons.restore_rounded, 'LANJUTKAN memuat simpanan terakhir dalam keadaan jeda.'),
    ],
    body: [
      _L([
        'Gim **menyimpan otomatis tiap 5 hari**.',
        'Tombol **Menu utama** (ikon rumah) menjeda gim dan menyimpannya sebelum keluar.',
        'Dari menu, tombol **LANJUTKAN** akan memuat simpanan terakhir. Gim mulai dalam keadaan jeda, tekan Play untuk melanjutkan.',
        'Memulai kampanye baru **menimpa** simpanan lama setelah kampanye baru berjalan, dan gim akan meminta konfirmasi lebih dulu.',
        'Setelah menang atau kalah, simpanan dihapus.',
      ]),
      _N('Selamat bermain, dan semoga bahasamu menjadi jembatan peradaban!'),
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  ISI ENSIKLOPEDIA (dari README.md)
// ─────────────────────────────────────────────────────────────────────────────

const List<_Entry> _entries = [
  // ── Doktrin ────────────────────────────────────────────────────────────────
  _Entry(_Cat.doktrin, 'Pidgin Niaga', 'Cepat menular lewat pelabuhan',
      icon: Icons.sailing_rounded,
      facts: [
        ('Kekuatan', 'Cepat menular lewat pelabuhan, ancaman dunia naik lebih lambat'),
        ('Kelemahan', 'Sulit menembus negara maju, rawan pecah dialek'),
      ],
      body: 'Salah satu doktrin yang disarankan untuk pemula.'),
  _Entry(_Cat.doktrin, 'Bahasa Kitab', 'Penutur fasih tidak pernah lupa',
      icon: Icons.auto_stories_rounded,
      facts: [
        ('Kekuatan', 'Penutur fasih tidak pernah lupa dan kebal pecah dialek'),
        ('Kelemahan', 'Awal penyebaran lambat'),
      ]),
  _Entry(_Cat.doktrin, 'Gelombang Pop', 'Viral sangat cepat',
      icon: Icons.music_note_rounded,
      facts: [
        ('Kekuatan', 'Viral sangat cepat, banyak gelembung CIP'),
        ('Kelemahan', 'Pemula cepat bosan bila tidak dibakukan'),
      ],
      body: 'Salah satu doktrin yang disarankan untuk pemula.'),
  _Entry(_Cat.doktrin, 'Teknokrat', 'Menembus negara maju tanpa syarat',
      icon: Icons.memory_rounded,
      facts: [
        ('Kekuatan', 'Menembus negara maju tanpa syarat, riset AI melambat'),
        ('Kelemahan', 'Sulit tumbuh di negara kurang digital'),
      ]),
  _Entry(_Cat.doktrin, 'Dekrit Imperial', 'Modal awal besar, dekrit murah',
      icon: Icons.gavel_rounded,
      facts: [
        ('Kekuatan', 'Modal awal besar, dekrit dan lobi lebih murah'),
        ('Kelemahan', 'Dunia cepat waspada, efek teknologi menaikkan ancaman lebih besar'),
      ]),

  // ── Aksara ─────────────────────────────────────────────────────────────────
  _Entry(_Cat.aksara, 'Alfabet Fonemis', 'Mudah diketik, cepat viral',
      facts: [
        ('Kelebihan', 'Mudah diketik dan cepat viral'),
        ('Kekurangan', 'Lebih rawan pecah dialek'),
      ]),
  _Entry(_Cat.aksara, 'Abugida / Silabis', 'Seimbang antara tular dan prestise',
      facts: [
        ('Kelebihan', 'Seimbang antara daya tular dan prestise'),
      ]),
  _Entry(_Cat.aksara, 'Logografis', 'Sangat berprestise, tahan dialek',
      facts: [
        ('Kelebihan', 'Sangat berprestise dan tahan pecah dialek'),
        ('Kekurangan', 'Lebih lambat menular'),
      ]),

  // ── Fonologi ───────────────────────────────────────────────────────────────
  _Entry(_Cat.fonologi, 'Isolatif Non-Tonal', 'Daya tular tinggi',
      facts: [
        ('Efek', 'Daya tular tinggi, sedikit dominasi'),
      ]),
  _Entry(_Cat.fonologi, 'Aglutinatif Harmonis', 'Prestise naik, dialek turun',
      facts: [
        ('Efek', 'Prestise naik, risiko dialek turun'),
      ]),
  _Entry(_Cat.fonologi, 'Tonal Melodis', 'Dominasi bahasa ibu kuat',
      facts: [
        ('Efek', 'Dominasi bahasa ibu kuat, daya tular sedikit turun'),
      ]),

  // ── Kesulitan ──────────────────────────────────────────────────────────────
  _Entry(_Cat.kesulitan, 'Santai', 'Dunia Kosmopolitan',
      icon: Icons.wb_sunny_rounded,
      facts: [
        ('Rasanya', 'Dunia ramah. Krisis nyaris tidak ada, CIP melimpah, teknologi lebih murah'),
        ('Cocok untuk', 'Belajar'),
      ]),
  _Entry(_Cat.kesulitan, 'Normal', 'Geopolitik Realistis',
      icon: Icons.balance_rounded,
      facts: [
        ('Rasanya', 'Tekanan datang bertahap seiring kamu tumbuh'),
      ]),
  _Entry(_Cat.kesulitan, 'Puris Ekstrem', 'Nasionalisme Ketat',
      icon: Icons.local_fire_department_rounded,
      facts: [
        ('Rasanya', 'Warga sangat nasionalis, krisis sering, lawan menyerang keras sejak awal, AI ngebut'),
        ('Cocok untuk', 'Pemain yang sudah mahir'),
      ]),

  // ── Penutur ────────────────────────────────────────────────────────────────
  _Entry(_Cat.penutur, 'Belum Terpapar', 'Belum kenal bahasamu',
      icon: Icons.person_outline_rounded,
      facts: [('Dihitung untuk menang?', 'Tidak')]),
  _Entry(_Cat.penutur, 'Pemula (L2)', 'Baru kenal, cepat lupa',
      icon: Icons.person_rounded,
      facts: [('Dihitung untuk menang?', 'Tidak')],
      body: 'Ubah pemula menjadi fasih lewat Sertifikasi Baku dan teknologi kefasihan.'),
  _Entry(_Cat.penutur, 'Fasih', 'Lancar berbicara',
      icon: Icons.record_voice_over_rounded,
      facts: [('Dihitung untuk menang?', 'Ya')]),
  _Entry(_Cat.penutur, 'Penutur Asli (L1)', 'Dipakai di rumah, diwariskan',
      icon: Icons.home_rounded,
      facts: [('Dihitung untuk menang?', 'Ya')]),

  // ── Gelembung ──────────────────────────────────────────────────────────────
  _Entry(_Cat.gelembung, 'Gelembung Kuning', 'Tren',
      icon: Icons.circle_rounded,
      facts: [
        ('Artinya', 'Kabar baik: jangkauan baru atau ambang tercapai'),
        ('Kalau diketuk', '+CIP'),
        ('Auto-collect', 'Bisa diambil otomatis, dengan hadiah sedikit lebih kecil'),
      ]),
  _Entry(_Cat.gelembung, 'Gelembung Merah', 'Purisme',
      icon: Icons.circle_rounded,
      facts: [
        ('Artinya', 'Gerakan penolak bahasa muncul'),
        ('Kalau diketuk', '+CIP dan purisme negara itu turun sedikit'),
      ]),
  _Entry(_Cat.gelembung, 'Gelembung Ungu', 'Dialek',
      icon: Icons.circle_rounded,
      facts: [
        ('Artinya', 'Dialek mulai bergeser'),
        ('Kalau diketuk', '+CIP dan risiko pecah dialek turun'),
      ]),
  _Entry(_Cat.gelembung, 'Gelembung Oranye', 'Serangan lawan',
      icon: Icons.circle_rounded,
      facts: [
        ('Artinya', 'Blok bahasa lain menyerang'),
        ('Kalau diketuk', '+CIP'),
      ]),
  _Entry(_Cat.gelembung, 'Gelembung Hijau', 'Titik mula',
      icon: Icons.circle_rounded,
      facts: [('Kalau diketuk', '+CIP')]),

  // ── Kekuatan ───────────────────────────────────────────────────────────────
  _Entry(_Cat.kekuatan, 'Daya Tular', 'Seberapa cepat bahasa menular',
      icon: Icons.bolt_rounded,
      facts: [
        ('Pengaruh', 'Kecepatan menular ke negara baru dan orang baru'),
        ('Baik bila', 'Tinggi'),
      ]),
  _Entry(_Cat.kekuatan, 'Prestise', 'Atap dan syarat teknologi tinggi',
      icon: Icons.workspace_premium_rounded,
      facts: [
        ('Pengaruh', 'Atap penyebaran, daya tarik, dan syarat membuka teknologi tinggi'),
        ('Baik bila', 'Tinggi'),
      ]),
  _Entry(_Cat.kekuatan, 'Dominasi L1', 'Fasih menjadi penutur asli',
      icon: Icons.home_rounded,
      facts: [
        ('Pengaruh', 'Seberapa cepat penutur fasih menjadi penutur asli'),
        ('Baik bila', 'Tinggi'),
      ]),
  _Entry(_Cat.kekuatan, 'Risiko Kreol', 'Peluang pecah jadi dialek liar',
      icon: Icons.call_split_rounded,
      facts: [
        ('Pengaruh', 'Peluang bahasa pecah menjadi dialek liar di negara tertentu'),
        ('Baik bila', 'Rendah'),
      ]),

  // ── Teknologi ──────────────────────────────────────────────────────────────
  _Entry(_Cat.teknologi, 'Tab Linguistik', '8 simpul aturan bahasa',
      icon: Icons.translate_rounded,
      body: 'Aturan bahasa itu sendiri: ejaan, tata bahasa, kosakata.'),
  _Entry(_Cat.teknologi, 'Tab Media & Vektor', '8 simpul penyebar budaya',
      icon: Icons.movie_rounded,
      body: 'Meme, musik, film, gim, komik.'),
  _Entry(_Cat.teknologi, 'Tab Institusi Global', '8 simpul lembaga dunia',
      icon: Icons.account_balance_rounded,
      body: 'Universitas, penerbangan, bank, sekolah, PBB.'),
  _Entry(_Cat.teknologi, 'Tab Sosiokultural', '8 simpul budaya sehari-hari',
      icon: Icons.diversity_3_rounded,
      body: 'Sapaan egaliter, dongeng lokal, pariwisata, pernikahan campuran.'),
  _Entry(_Cat.teknologi, 'Jaringan Fansub & VPN', 'Kunci negara berfirewall',
      icon: Icons.vpn_lock_rounded,
      facts: [('Membuka', 'Tiongkok, Rusia, Iran, Kazakhstan')]),
  _Entry(_Cat.teknologi, 'Indeks Jurnal Sains', 'Akses negara maju Tier-1',
      icon: Icons.science_rounded,
      facts: [('Efek', 'Membuka negara maju Tier-1 sekaligus memperlambat riset AI')]),
  _Entry(_Cat.teknologi, 'Sintaks Pemrograman & Korpus AI', 'Akses Tier-1, AI melambat',
      icon: Icons.code_rounded,
      facts: [('Efek', 'Membuka negara maju Tier-1 sekaligus memperlambat riset AI')]),
  _Entry(_Cat.teknologi, 'Piagam Koeksistensi Bahasa Daerah', 'Meredam boikot nasionalis',
      icon: Icons.handshake_rounded,
      facts: [('Efek', 'Menurunkan boikot nasionalis')]),
  _Entry(_Cat.teknologi, 'Protokol Tunggal Diplomasi PBB', 'Simpul terakhir',
      icon: Icons.public_rounded,
      facts: [
        ('Efek', 'Membuka atap adopsi 100% (kecuali negara sedang embargo)'),
        ('Catatan', 'Tidak bisa dicabut'),
      ]),

  // ── Jalur ──────────────────────────────────────────────────────────────────
  _Entry(_Cat.jalur, 'Jalur Darat (Kereta)', 'Menular ke tetangga',
      icon: Icons.train_rounded,
      facts: [('Syarat', 'Negara bertetangga')]),
  _Entry(_Cat.jalur, 'Jalur Laut (Kapal)', 'Menular lewat pelabuhan',
      icon: Icons.directions_boat_rounded,
      facts: [('Syarat', 'Negara punya pelabuhan besar')]),
  _Entry(_Cat.jalur, 'Jalur Udara (Pesawat)', 'Menular lewat bandara',
      icon: Icons.flight_rounded,
      facts: [('Syarat', 'Negara punya bandara besar, prestise ≥ 18')]),

  // ── Hambatan ───────────────────────────────────────────────────────────────
  _Entry(_Cat.hambatan, 'Firewall Digital', 'Tiongkok, Rusia, Iran, Kazakhstan',
      icon: Icons.local_fire_department_rounded,
      facts: [('Solusi', 'Teknologi Jaringan Fansub & VPN')]),
  _Entry(_Cat.hambatan, 'Ekonomi Tier-1', 'AS, Jerman, Jepang, dkk.',
      icon: Icons.attach_money_rounded,
      facts: [('Solusi', 'Teknologi akses Tier-1 atau doktrin Teknokrat')],
      body: 'Atap adopsi negara sangat kaya sangat rendah sampai kamu punya akses khusus.'),
  _Entry(_Cat.hambatan, 'Embargo', 'Perbatasan tertutup',
      icon: Icons.do_not_disturb_on_rounded,
      facts: [('Dampak', 'Penyebaran nyaris berhenti')],
      body: 'Bisa dibuka lewat Diplomasi Parlemen atau lobi di Kaukus.'),
  _Entry(_Cat.hambatan, 'Atap Adopsi', 'Batas maksimal tiap negara',
      icon: Icons.vertical_align_top_rounded,
      facts: [('Naikkan dengan', 'Prestise tinggi, keterbukaan budaya, dan landmark')]),

  // ── Krisis ─────────────────────────────────────────────────────────────────
  _Entry(_Cat.krisis, 'Tahap 1: Debat Parlemen', 'Adopsi sekitar 16% (Normal)',
      icon: Icons.record_voice_over_rounded,
      body: 'Politisi mulai bersuara, purisme naik.'),
  _Entry(_Cat.krisis, 'Tahap 2: Proteksi & Kuota', 'Adopsi sekitar 36% (Normal)',
      icon: Icons.shield_rounded,
      body: 'Pemerintah memajaki media asing, sebagian pemula hilang, bisa muncul krisis.'),
  _Entry(_Cat.krisis, 'Tahap 3: Darurat Identitas', 'Fasih sekitar 62% (Normal)',
      icon: Icons.priority_high_rounded,
      body: 'Muncul keputusan sulit. Pilihan yang tampak gratis biasanya punya harga tersembunyi.'),
  _Entry(_Cat.krisis, 'Boikot Nasionalis', 'Pertumbuhan anjlok',
      icon: Icons.block_rounded,
      facts: [
        ('Dampak', 'Pertumbuhan anjlok dan penutur terus berkurang'),
        ('Solusi', 'Diplomasi Parlemen, Piagam Koeksistensi'),
      ]),
  _Entry(_Cat.krisis, 'Sensor Algoritma', 'Platform memblokir bahasamu',
      icon: Icons.filter_alt_off_rounded,
      facts: [('Dampak', 'Platform digital memblokir bahasamu')]),
  _Entry(_Cat.krisis, 'Mutasi Pijin Liar', 'Pecah jadi dialek terpisah',
      icon: Icons.call_split_rounded,
      facts: [
        ('Dampak', 'Bahasa melenceng cepat menjadi dialek terpisah'),
        ('Solusi', 'Sertifikasi Baku'),
      ]),
  _Entry(_Cat.krisis, 'Intervensi Blok Asing', 'Kursus tandingan bersubsidi',
      icon: Icons.flag_circle_rounded,
      facts: [('Dampak', 'Blok lawan mensubsidi kursus tandingan')]),
  _Entry(_Cat.krisis, 'Pemberontakan Sekolah Bawah Tanah', 'Akibat pemaksaan berlebihan',
      icon: Icons.school_rounded,
      facts: [
        ('Penyebab', 'Dekrit Asimilasi Paksa dibiarkan terlalu lama'),
        ('Dampak', 'Menghancurkan banyak penutur dan menutup perbatasan'),
      ]),

  // ── Operasi ────────────────────────────────────────────────────────────────
  _Entry(_Cat.operasi, 'Ekspedisi Media', '8 CIP • 25 hari',
      icon: Icons.movie_filter_rounded,
      facts: [('Fungsi', 'Mendorong penutur baru setiap hari secara damai')]),
  _Entry(_Cat.operasi, 'Diplomasi Parlemen', '10 CIP • 30 hari',
      icon: Icons.account_balance_rounded,
      facts: [('Fungsi', 'Menurunkan purisme dan gejolak, membuka embargo')]),
  _Entry(_Cat.operasi, 'Sertifikasi Baku', '7 CIP • 25 hari',
      icon: Icons.verified_rounded,
      facts: [('Fungsi', 'Mengubah pemula menjadi fasih, mencegah dialek liar')]),
  _Entry(_Cat.operasi, 'Sabotase Server AI', '15 CIP • 35 hari',
      icon: Icons.dns_rounded,
      facts: [('Fungsi', 'Memundurkan riset AI global 7%')]),
  _Entry(_Cat.operasi, 'Dekrit Asimilasi Paksa', '9 CIP • tanpa batas',
      icon: Icons.gavel_rounded,
      facts: [
        ('Fungsi', 'Penutur fasih melonjak menjadi penutur asli, atap adopsi jebol'),
        ('Risiko', 'Gejolak bawah tanah naik (100% = pemberontakan), ancaman dunia naik, prestise turun'),
        ('Jeda', 'Sekitar 25 hari setelah dicabut sebelum bisa dipasang lagi'),
      ],
      body: 'Pakai seperti obat keras: sebentar saja, lalu cabut sebelum gejolak penuh.'),
  _Entry(_Cat.operasi, 'Padamkan Krisis', '6 CIP • seketika',
      icon: Icons.fire_extinguisher_rounded,
      facts: [('Catatan', 'Hanya muncul bila ada krisis di negara itu')]),

  // ── Pesaing ────────────────────────────────────────────────────────────────
  _Entry(_Cat.pesaing, 'Tujuh Blok Bahasa', 'Inggris, Mandarin, dan kawan-kawan',
      icon: Icons.language_rounded,
      facts: [
        ('Blok', 'Inggris, Mandarin, Spanyol-Portugis, Prancis, Arab, Rusia, bahasa lokal'),
        ('Perilaku', 'Berkembang sendiri, bisa viral, menyebar ke tetangga, pelabuhan, dan bandara'),
        ('Pangkalan', 'Punya pusat dan sayap sendiri (ikon bintang dan hub di peta)'),
      ]),
  _Entry(_Cat.pesaing, 'Serangan Balik', 'Dipicu ancaman dunia tinggi',
      icon: Icons.shield_rounded,
      facts: [
        ('Pemicu', 'Ancaman dunia tinggi, setelah masa tenang awal'),
        ('Tanda', 'Panah berwarna ungu atau warna blok'),
      ]),
  _Entry(_Cat.pesaing, 'Cara Melawan', 'Fasih, rebut pusat, jaga ancaman',
      icon: Icons.sports_martial_arts_rounded,
      facts: [
        ('Kefasihan', 'Makin banyak warga fasih, makin luruh bahasa lawan'),
        ('Rebut pusat', 'Kefasihan ≥ 45% di negara pusat lawan melemahkannya'),
        ('Ancaman dunia', 'Jaga tetap rendah'),
      ]),

  // ── Pangkalan ──────────────────────────────────────────────────────────────
  _Entry(_Cat.pangkalan, 'Pusat', 'Negara asal bahasamu',
      icon: Icons.star_rounded,
      facts: [
        ('Efek', 'Penyebaran dari sana lebih cepat, tekanan lawan lebih kecil'),
        ('Catatan', 'Tidak bisa diubah selama kampanye'),
      ]),
  _Entry(_Cat.pangkalan, 'Sayap', 'Pangkalan tambahan, maksimal 3',
      icon: Icons.hub_rounded,
      facts: [
        ('Biaya', '30, 45, 65 CIP (naik tiap sayap)'),
        ('Syarat', 'Adopsi ≥ 75%, fasih ≥ 35%, prestise ≥ 30, kawasan makro berbeda, tidak krisis/embargo'),
        ('Risiko', 'Warga lebih nasionalis, ancaman dunia naik, biaya pemeliharaan. Adopsi < 40% membuat sayap runtuh dan prestise turun 4'),
      ]),

  // ── Dewan ──────────────────────────────────────────────────────────────────
  _Entry(_Cat.dewan, 'Pintu Dewan', 'Terbuka otomatis',
      icon: Icons.lock_open_rounded,
      facts: [('Syarat', 'Paparan dunia 12%, atau fasih ≥ 25% di 3 negara')]),
  _Entry(_Cat.dewan, 'Sidang', 'Kursi parlemen dan resolusi',
      icon: Icons.how_to_vote_rounded,
      facts: [
        ('Warna kursi', 'Hijau = sekutu, kuning = goyah, merah = oposisi'),
        ('Menang', 'CIP dan prestise'),
        ('Kalah', 'Sanksi: pemula di negara oposisi berkurang dan AI maju'),
        ('Jamuan Diplomasi', '12 CIP: menarik hingga 3 negara ke kubu sekutu dan menurunkan ancaman'),
      ]),
  _Entry(_Cat.dewan, 'Kursi P5', 'Lima adidaya pemegang veto',
      icon: Icons.chair_rounded,
      body: 'Dikuasai kefasihan atau dilobi. AS, Tiongkok, Inggris, Prancis, dan Rusia.'),
  _Entry(_Cat.dewan, 'Kaukus', 'Lobi negara satu per satu',
      icon: Icons.groups_rounded,
      facts: [
        ('Biaya', '5 CIP per negara'),
        ('Efek', 'Negara non-sekutu berubah jadi sekutu dan embargonya dibuka'),
      ]),
  _Entry(_Cat.dewan, 'Sekutu & Oposisi', 'Siapa memihak siapa',
      icon: Icons.balance_rounded,
      facts: [
        ('Sekutu', 'Kefasihan ≥ 38% atau sudah dilobi'),
        ('Oposisi', 'Sedang krisis, embargo, atau sangat nasionalis di tengah ancaman tinggi'),
      ]),

  // ── Landmark ───────────────────────────────────────────────────────────────
  _Entry(_Cat.landmark, 'Landmark: Asia Tenggara & Oseania', 'Atap adopsi +25%',
      facts: [('Efek', 'Atap adopsi +25%, penutur tidak mudah lupa')]),
  _Entry(_Cat.landmark, 'Landmark: Asia Timur', 'Menembus firewall',
      facts: [('Efek', 'Menembus firewall, riset AI mundur 8%')]),
  _Entry(_Cat.landmark, 'Landmark: Timur Tengah & Afrika Utara', 'Purisme turun',
      facts: [('Efek', 'Purisme turun, boikot dicegah')]),
  _Entry(_Cat.landmark, 'Landmark: Afrika Sub-Sahara', 'Pertumbuhan berlipat',
      facts: [('Efek', 'Pertumbuhan penutur berlipat, dialek liar diredam')]),
  _Entry(_Cat.landmark, 'Landmark: Eropa Barat & Utara', 'Membuka atap Tier-1',
      facts: [('Efek', 'Membuka atap negara maju Tier-1')]),
  _Entry(_Cat.landmark, 'Landmark: Benua Amerika', '+10 prestise',
      facts: [('Efek', '+10 prestise, penutur asli lebih cepat')],
      body: 'Syarat membangun landmark: rata-rata kefasihan kawasan minimal 20% dan CIP cukup (15 sampai 20). Ada delapan kawasan, masing-masing punya satu landmark.'),

  // ── Riset AI ───────────────────────────────────────────────────────────────
  _Entry(_Cat.ai, 'Riset AI Penerjemah', 'Kalah bila mencapai 100%',
      facts: [
        ('Sifat', 'Selalu naik, makin cepat bila ancaman dunia tinggi'),
        ('Tanda bahaya', 'Lingkaran robot berkedip saat mendekati penuh'),
      ]),
  _Entry(_Cat.ai, 'Memperlambat & Memundurkan AI', 'Enam cara',
      icon: Icons.undo_rounded,
      facts: [
        ('Teknologi', 'Jurnal Sains dan Korpus AI'),
        ('Sabotase Server AI', '15 CIP, mundur 7%'),
        ('Menang sidang', 'Mundur 6%'),
        ('Landmark Asia Timur', 'Mundur 8%'),
        ('Keputusan sulit', 'Tolak tawaran data AI'),
        ('Doktrin', 'Teknokrat (lebih lambat)'),
      ]),
  _Entry(_Cat.ai, 'Ancaman Dunia', 'Pemicu serangan balik dan AI ngebut',
      icon: Icons.public_rounded,
      body: 'Jaga tetap rendah: jangan terlalu sering memakai dekrit paksa, jangan buru-buru membangun banyak sayap, dan manfaatkan Diplomasi Parlemen serta Jamuan.'),

  // ── Istilah ────────────────────────────────────────────────────────────────
  _Entry(_Cat.istilah, 'CIP', 'Cultural Influence Points',
      body: 'Poin pengaruh budaya, mata uang gim.'),
  _Entry(_Cat.istilah, 'L1 / L2', 'Bahasa ibu / bahasa kedua',
      body: 'L1 adalah bahasa ibu (penutur asli), L2 adalah bahasa kedua (pemula).'),
  _Entry(_Cat.istilah, 'Kreol', 'Bahasa pecah jadi dialek baru',
      body: 'Bahasa pecah menjadi dialek baru yang terpisah. Pantau Risiko Kreol agar tetap rendah.'),
  _Entry(_Cat.istilah, 'Purisme', 'Keinginan mempertahankan bahasa lokal',
      body: 'Keinginan warga mempertahankan bahasa lokal. Makin tinggi purisme, makin keras penolakan.'),
  _Entry(_Cat.istilah, 'Embargo', 'Perbatasan tertutup',
      body: 'Perbatasan tertutup sehingga penyebaran terhambat.'),
  _Entry(_Cat.istilah, 'Atap Adopsi', 'Batas maksimal penutur',
      body: 'Batas maksimal persentase penutur di suatu negara.'),
  _Entry(_Cat.istilah, 'Tier-1', 'Ekonomi sangat besar',
      body: 'Negara dengan ekonomi sangat besar, misalnya AS, Jerman, dan Jepang.'),
  _Entry(_Cat.istilah, 'P5', 'Lima adidaya pemegang veto',
      body: 'AS, Tiongkok, Inggris, Prancis, dan Rusia.'),
  _Entry(_Cat.istilah, 'Hub / Pusat', 'Pangkalan utama sebuah bahasa',
      body: 'Pangkalan utama sebuah bahasa. Pusat sebuah bahasa bisa dilemahkan bila kefasihan di sana ≥ 45%.'),
];

// ─────────────────────────────────────────────────────────────────────────────
//  KOMPONEN UMUM
// ─────────────────────────────────────────────────────────────────────────────

const TextStyle _bodyStyle = TextStyle(
  fontSize: 14,
  height: 1.55,
  fontWeight: FontWeight.w600,
  color: _C.ink,
);

class _FlatButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color? color;
  final Color foreground;
  final VoidCallback onTap;
  final double height;
  final double? width;
  final double fontSize;
  final bool iconAfter;

  const _FlatButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
    this.foreground = Colors.white,
    this.height = 52,
    this.width,
    this.fontSize = 13,
    this.iconAfter = false,
  });

  @override
  State<_FlatButton> createState() => _FlatButtonState();
}

class _FlatButtonState extends State<_FlatButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final filled = widget.color != null;
    final icon = Icon(widget.icon, size: 22, color: widget.foreground);
    final label = Text(
      widget.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: widget.fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.9,
        color: widget.foreground,
      ),
    );
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.97 : (_hover ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 120),
          child: Container(
            width: widget.width,
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: filled ? widget.color : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: filled ? null : Border.all(color: _inkA(0.16), width: 2),
            ),
            child: Row(
              mainAxisSize:
              widget.width == null ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!widget.iconAfter) ...[icon, const SizedBox(width: 10)],
                Flexible(child: label),
                if (widget.iconAfter) ...[const SizedBox(width: 10), icon],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Panel seni tanpa kotak: cahaya lembut di belakang objek.
class _ArtPane extends StatelessWidget {
  final Color bg;
  final CustomPainter painter;
  const _ArtPane({required this.bg, required this.painter});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.25, 0.0),
                radius: 0.85,
                colors: [bg, bg.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
        RepaintBoundary(
          child: SizedBox.expand(child: CustomPaint(painter: painter)),
        ),
      ],
    );
  }
}

Widget _fadeEdges(Widget child, {required bool horizontal}) {
  const clear = Color(0x00FFFFFF);
  const solid = Color(0xFFFFFFFF);
  final masked = ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => LinearGradient(
      begin: horizontal ? Alignment.centerLeft : Alignment.topCenter,
      end: horizontal ? Alignment.centerRight : Alignment.bottomCenter,
      colors: horizontal
          ? const [clear, solid]
          : const [clear, solid, solid, clear],
      stops: horizontal ? const [0.0, 0.5] : const [0.0, 0.08, 0.6, 1.0],
    ).createShader(r),
    child: child,
  );
  if (!horizontal) return masked;
  return ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [clear, solid, solid, clear],
      stops: [0.0, 0.06, 0.94, 1.0],
    ).createShader(r),
    child: masked,
  );
}

class _Medal extends StatelessWidget {
  final Color accent;
  final IconData icon;
  final double size;
  const _Medal({required this.accent, required this.icon, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Icon(icon, size: size * 0.5, color: Colors.white),
    );
  }
}

class _Backdrop extends StatelessWidget {
  final Color accent;
  const _Backdrop({required this.accent});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: accent),
      duration: const Duration(milliseconds: 350),
      builder: (context, col, _) {
        final a = col ?? accent;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_tint(a, 0.05), _tint(a, 0.16), _tint(a, 0.36)],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: RepaintBoundary(
            child: SizedBox.expand(
              child: CustomPaint(painter: _GlyphPatternPainter(a)),
            ),
          ),
        );
      },
    );
  }
}

class _VDots extends StatelessWidget {
  final int count;
  final int index;
  final Color accent;
  final bool arrows;
  final ValueChanged<int> onTap;
  const _VDots({
    required this.count,
    required this.index,
    required this.accent,
    required this.arrows,
    required this.onTap,
  });

  Widget _mini(IconData icon, VoidCallback? cb) => AnimatedOpacity(
    opacity: cb == null ? 0.3 : 1,
    duration: const Duration(milliseconds: 200),
    child: Material(
      color: Colors.white,
      shape: CircleBorder(side: BorderSide(color: _inkA(0.14), width: 2)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: cb,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 20, color: _C.ink),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (arrows) ...[
          _mini(Icons.keyboard_arrow_up_rounded,
              index > 0 ? () => onTap(index - 1) : null),
          const SizedBox(height: 6),
        ],
        for (int i = 0; i < count; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: 8,
                height: i == index ? 26 : 8,
                decoration: BoxDecoration(
                  color: i == index ? accent : _inkA(0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        if (arrows) ...[
          const SizedBox(height: 6),
          _mini(Icons.keyboard_arrow_down_rounded,
              index < count - 1 ? () => onTap(index + 1) : null),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LAYAR UTAMA
// ─────────────────────────────────────────────────────────────────────────────

class GuideEncyclopediaScreen extends StatefulWidget {
  /// 0 = Panduan, 1 = Ensiklopedia, 2 = Tentang.
  final int initialTab;
  const GuideEncyclopediaScreen({super.key, this.initialTab = 0});

  static Future<void> open(BuildContext context, {int tab = 0}) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => GuideEncyclopediaScreen(initialTab: tab),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  State<GuideEncyclopediaScreen> createState() =>
      _GuideEncyclopediaScreenState();
}

class _GuideEncyclopediaScreenState extends State<GuideEncyclopediaScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  late int _tab = widget.initialTab.clamp(0, 2).toInt();
  Color _guideAccent = _chapters.first.accent;
  Color _encAccent = _C.primary;

  Color get _accent => switch (_tab) {
    0 => _guideAccent,
    1 => _encAccent,
    _ => _C.primary,
  };

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Widget _backButton(bool narrow) {
    return InkWell(
      onTap: () => Navigator.of(context).maybePop(),
      borderRadius: BorderRadius.circular(14),
      splashColor: _C.primary.withValues(alpha: 0.15),
      highlightColor: Colors.transparent,
      child: Container(
        height: 38,
        padding: EdgeInsets.symmetric(horizontal: narrow ? 10 : 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _inkA(0.14), width: 2),
        ),
        child: Row(
          children: [
            const Icon(Icons.arrow_back_rounded, color: _C.ink, size: 18),
            if (!narrow) ...[
              const SizedBox(width: 6),
              const Text(
                'KEMBALI',
                style: TextStyle(
                  color: _C.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _header() {
    final narrow = MediaQuery.sizeOf(context).width < 520;
    const tabs = [
      ('PANDUAN', Icons.menu_book_rounded),
      ('ENSIKLOPEDIA', Icons.travel_explore_rounded),
      ('TENTANG', Icons.info_outline_rounded),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              _backButton(narrow),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PUSAT INFORMASI  •  $_kGameTitle1 $_kGameTitle2',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: _tone(_accent),
                      ),
                    ),
                    const Text(
                      'PANDUAN & ENSIKLOPEDIA',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                        color: _C.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (int i = 0; i < tabs.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  flex: narrow ? (i == _tab ? 3 : 1) : 1,
                  child: _TabPill(
                    label: tabs[i].$1,
                    icon: tabs[i].$2,
                    selected: i == _tab,
                    iconOnly: narrow && i != _tab,
                    accent: _accent,
                    onTap: () => setState(() => _tab = i),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _C.bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _Backdrop(accent: _accent),
            SafeArea(
              child: Column(
                children: [
                  _header(),
                  const SizedBox(height: 4),
                  Expanded(
                    child: IndexedStack(
                      index: _tab,
                      children: [
                        _GuideTab(
                          anim: _anim,
                          onAccent: (c) => setState(() => _guideAccent = c),
                        ),
                        _EncTab(
                          anim: _anim,
                          onAccent: (c) => setState(() => _encAccent = c),
                        ),
                        _AboutTab(anim: _anim),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool iconOnly;
  final Color accent;
  final VoidCallback onTap;
  const _TabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.iconOnly,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : _C.ink;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? _tone(accent) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: selected
              ? null
              : Border.all(color: _inkA(0.14), width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: fg),
            if (!iconOnly) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                    color: fg,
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
//  TAB PANDUAN
// ─────────────────────────────────────────────────────────────────────────────

class _GuideTab extends StatefulWidget {
  final Animation<double> anim;
  final ValueChanged<Color> onAccent;
  const _GuideTab({required this.anim, required this.onAccent});

  @override
  State<_GuideTab> createState() => _GuideTabState();
}

class _GuideTabState extends State<_GuideTab> {
  int _index = 0;
  final PageController _pc = PageController();

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (i < 0 || i >= _chapters.length) return;
    _pc.animateToPage(
      i,
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _showToc() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (ctx, sc) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: _C.primary, width: 2),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 10, 8),
                child: Row(
                  children: [
                    const Icon(Icons.list_alt_rounded, color: _C.primary),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'DAFTAR ISI',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          color: _C.ink,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: _C.ink),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: sc,
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                  itemCount: _chapters.length,
                  itemBuilder: (_, i) {
                    final ch = _chapters[i];
                    final cur = i == _index;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.of(ctx).pop(i),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: cur ? _tint(ch.accent, 0.14) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cur
                                  ? ch.accent
                                  : _inkA(0.12),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              _Medal(accent: ch.accent, icon: ch.icon),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ch.kicker,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2,
                                        color: _tone(ch.accent),
                                      ),
                                    ),
                                    Text(
                                      ch.title,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900,
                                        color: _C.ink,
                                      ),
                                    ),
                                    Text(
                                      ch.subtitle,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _C.inkSoft,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (cur)
                                Icon(Icons.visibility_rounded,
                                    color: ch.accent, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (picked != null) _go(picked);
  }

  Widget _page(int i) {
    return AnimatedBuilder(
      animation: _pc,
      builder: (context, _) {
        final d = _pageDelta(_pc, i, _index);
        final ad = d.abs().clamp(0.0, 1.0).toDouble();
        return Opacity(
          opacity: (1 - ad * 1.2).clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(0, -d * 50),
            child: Transform.scale(
              scale: 1 - 0.05 * ad,
              child: _ObjCard(
                chapter: _chapters[i],
                anim: i == _index
                    ? widget.anim
                    : const AlwaysStoppedAnimation<double>(0.0),
                onRead: () => _showChapter(context, _chapters[i], widget.anim),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = _chapters.length;
    final ch = _chapters[_index];
    final narrow = MediaQuery.sizeOf(context).width < 520;
    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) =>
          _arrowKeys(e, () => _go(_index - 1), () => _go(_index + 1)),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) => Stack(
                fit: StackFit.expand,
                children: [
                  ScrollConfiguration(
                    behavior: const _DragAnywhere(),
                    child: PageView.builder(
                      scrollDirection: Axis.vertical,
                      controller: _pc,
                      itemCount: n,
                      onPageChanged: (i) {
                        setState(() => _index = i);
                        widget.onAccent(_chapters[i].accent);
                      },
                      itemBuilder: (_, i) => _page(i),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _VDots(
                          count: n,
                          index: _index,
                          accent: ch.accent,
                          arrows: c.maxHeight >= 520,
                          onTap: _go,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: SizedBox(
              height: 42,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (!narrow)
                    Text(
                      '${_index + 1} / $n',
                      style: const TextStyle(
                        color: _C.ink,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _FlatButton(
                      label: narrow ? 'ISI' : 'DAFTAR ISI',
                      icon: Icons.list_alt_rounded,
                      foreground: _C.ink,
                      fontSize: 12,
                      height: 42,
                      onTap: _showToc,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _FlatButton(
                      label: narrow ? 'BACA' : 'BACA LENGKAP',
                      icon: Icons.auto_stories_rounded,
                      iconAfter: true,
                      color: Color.lerp(ch.accent, _C.ink, 0.18)!,
                      fontSize: 12,
                      height: 42,
                      onTap: () => _showChapter(context, ch, widget.anim),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu bab: teks di kiri, objek animasi di kanan (atau atas pada layar sempit).
class _ObjCard extends StatelessWidget {
  final _Chapter chapter;
  final Animation<double> anim;
  final VoidCallback onRead;
  const _ObjCard({
    required this.chapter,
    required this.anim,
    required this.onRead,
  });

  Widget _text(double w, bool wide) {
    final ch = chapter;
    final accent = ch.accent;
    return SizedBox(
      width: w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _tint(accent, 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              ch.kicker,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
                color: _tone(accent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            ch.title,
            style: TextStyle(
              fontSize: wide ? 34 : 24,
              height: 1.08,
              fontWeight: FontWeight.w900,
              color: _C.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ch.subtitle,
            style: TextStyle(
              fontSize: wide ? 17 : 14,
              fontWeight: FontWeight.w700,
              color: _tone(accent),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 72,
            height: 4,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          for (final (icon, text) in ch.rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _tint(accent, 0.16),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 17, color: _tone(accent)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        text,
                        style: TextStyle(
                          fontSize: wide ? 15 : 13,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: _C.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          InkWell(
            onTap: onRead,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.5), width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_stories_rounded, size: 17, color: _tone(accent)),
                  const SizedBox(width: 8),
                  Text(
                    'BACA SELENGKAPNYA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.9,
                      color: _tone(accent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ch = chapter;
    final art = _ArtPane(
      bg: _tint(ch.accent, 0.45),
      painter: _ObjPainter(ch.art, ch.accent, anim),
    );
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 720;
        Widget textBox(Alignment al, bool w) => LayoutBuilder(
          builder: (context, cc) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: al,
            child: _text(cc.maxWidth, w),
          ),
        );
        if (wide) {
          return Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: c.maxWidth * 0.62,
                child: _fadeEdges(art, horizontal: true),
              ),
              Positioned(
                left: 36,
                top: 6,
                bottom: 10,
                width: c.maxWidth * 0.44,
                child: textBox(Alignment.centerLeft, true),
              ),
            ],
          );
        }
        final artH = c.maxHeight * 0.42;
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: artH,
              child: _fadeEdges(art, horizontal: false),
            ),
            Positioned(
              left: 18,
              right: 40,
              top: artH - 6,
              bottom: 8,
              child: textBox(Alignment.topLeft, false),
            ),
          ],
        );
      },
    );
  }
}

// ── Lembar bacaan lengkap satu bab ───────────────────────────────────────────

void _showChapter(BuildContext context, _Chapter ch, Animation<double> anim) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 760),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      builder: (ctx, sc) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: ch.accent, width: 2),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Column(
            children: [
              Container(
                height: 124,
                color: _tint(ch.accent, 0.14),
                child: Stack(
                  children: [
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      width: 190,
                      child: _ArtPane(
                        bg: _tint(ch.accent, 0.5),
                        painter: _ObjPainter(ch.art, ch.accent, anim),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      top: 0,
                      bottom: 0,
                      right: 180,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ch.kicker,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.6,
                              color: _tone(ch.accent),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ch.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              height: 1.1,
                              fontWeight: FontWeight.w900,
                              color: _C.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: IconButton(
                        icon: const Icon(Icons.close_rounded, color: _C.ink),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: sc,
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
                  children: [for (final b in ch.body) _blockWidget(b, ch.accent)],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _blockWidget(_B b, Color accent) {
  switch (b) {
    case _P p:
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _rich(p.t, _bodyStyle, boldColor: _tone(accent)),
      );
    case _H h:
      return Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 10),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                h.t.toUpperCase(),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.9,
                  color: _tone(accent),
                ),
              ),
            ),
          ],
        ),
      );
    case _L l:
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          children: [
            for (final it in l.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 9, right: 12),
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration:
                        BoxDecoration(color: accent, shape: BoxShape.circle),
                      ),
                    ),
                    Expanded(
                      child: _rich(it, _bodyStyle, boldColor: _tone(accent)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    case _T t:
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: _tableWidget(t, accent),
      );
    case _N n:
      final col = n.warn ? _C.amber : accent;
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        decoration: BoxDecoration(
          color: _tint(col, 0.14),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: col.withValues(alpha: 0.55), width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              n.warn ? Icons.warning_amber_rounded : Icons.lightbulb_rounded,
              size: 22,
              color: _tone(col),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _rich(
                n.t,
                const TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: _C.ink,
                ),
                boldColor: _tone(col),
              ),
            ),
          ],
        ),
      );
  }
}

Widget _tableWidget(_T t, Color accent) {
  final cols = t.head.length;
  Widget cell(String s, {bool head = false, bool first = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    child: _rich(
      s,
      TextStyle(
        fontSize: head ? 10.5 : 12.5,
        height: 1.4,
        letterSpacing: head ? 0.8 : 0,
        fontWeight: head || first ? FontWeight.w900 : FontWeight.w600,
        color: head ? _tone(accent) : _C.ink,
      ),
    ),
  );
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: accent.withValues(alpha: 0.4), width: 2),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Table(
        columnWidths: {
          for (int i = 0; i < cols; i++)
            i: FlexColumnWidth(i == 0 ? 1.15 : (cols > 2 && i == cols - 1 ? 1.5 : 1.7)),
        },
        border: TableBorder(
          horizontalInside: BorderSide(color: _inkA(0.08)),
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(color: _tint(accent, 0.18)),
            children: [for (final h in t.head) cell(h.toUpperCase(), head: true)],
          ),
          for (final r in t.rows)
            TableRow(
              children: [
                for (int j = 0; j < cols; j++)
                  cell(j < r.length ? r[j] : '', first: j == 0),
              ],
            ),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB ENSIKLOPEDIA
// ─────────────────────────────────────────────────────────────────────────────

class _EncTab extends StatefulWidget {
  final Animation<double> anim;
  final ValueChanged<Color> onAccent;
  const _EncTab({required this.anim, required this.onAccent});

  @override
  State<_EncTab> createState() => _EncTabState();
}

class _EncTabState extends State<_EncTab> {
  final TextEditingController _ctrl = TextEditingController();
  String _q = '';
  _Cat? _cat;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<_Entry> get _filtered {
    final q = _q.trim().toLowerCase();
    return [
      for (final e in _entries)
        if ((_cat == null || e.cat == _cat) &&
            (q.isEmpty ||
                e.title.toLowerCase().contains(q) ||
                e.tagline.toLowerCase().contains(q) ||
                e.body.toLowerCase().contains(q) ||
                e.cat.label.toLowerCase().contains(q) ||
                e.facts.any((f) =>
                f.$1.toLowerCase().contains(q) ||
                    f.$2.toLowerCase().contains(q))))
          e,
    ];
  }

  void _pick(_Cat? c) {
    setState(() => _cat = c);
    widget.onAccent(c?.color ?? _C.primary);
  }

  Widget _chip(String label, IconData icon, Color color, bool sel, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: sel ? _tone(color) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: sel ? null : Border.all(color: _inkA(0.14), width: 2),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16, color: sel ? Colors.white : _tone(color)),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: sel ? Colors.white : _C.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: TextField(
                controller: _ctrl,
                onChanged: (v) => setState(() => _q = v),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _C.ink,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari doktrin, operasi, krisis, istilah…',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _C.inkSoft,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, color: _C.inkSoft),
                  suffixIcon: _q.isEmpty
                      ? null
                      : IconButton(
                    icon: const Icon(Icons.close_rounded, color: _C.inkSoft),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() => _q = '');
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: _inkA(0.14), width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _C.primary, width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: ScrollConfiguration(
                behavior: const _DragAnywhere(),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _chip('Semua', Icons.apps_rounded, _C.primary, _cat == null,
                            () => _pick(null)),
                    for (final c in _Cat.values)
                      _chip(c.label, c.icon, c.color, _cat == c, () => _pick(c)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${list.length} ENTRI',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: _tone(_cat?.color ?? _C.primary),
                  ),
                ),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off_rounded,
                        size: 54, color: _inkA(0.35)),
                    const SizedBox(height: 8),
                    const Text(
                      'Tidak ada entri yang cocok.',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _C.inkSoft,
                      ),
                    ),
                  ],
                ),
              )
                  : GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                gridDelegate:
                const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 320,
                  mainAxisExtent: 104,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: list.length,
                itemBuilder: (_, i) => _EntryCard(
                  entry: list[i],
                  onTap: () => _showEntry(context, list[i], widget.anim),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final _Entry entry;
  final VoidCallback onTap;
  const _EntryCard({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final col = entry.cat.color;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: col.withValues(alpha: 0.45), width: 2),
        ),
        child: Row(
          children: [
            _Medal(accent: col, icon: entry.iconOf, size: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.cat.label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: _tone(col),
                    ),
                  ),
                  Text(
                    entry.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      color: _C.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.tagline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: _C.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showEntry(BuildContext context, _Entry e, Animation<double> anim) {
  final col = e.cat.color;
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: col, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 150,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(
                      color: _tint(col, 0.12),
                      child: _ArtPane(
                        bg: _tint(col, 0.55),
                        painter: _ObjPainter(e.cat.art, col, anim),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded, color: _C.ink),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _tint(col, 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        e.cat.label.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                          color: _tone(col),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _Medal(accent: col, icon: e.iconOf, size: 46),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e.title,
                            style: const TextStyle(
                              fontSize: 22,
                              height: 1.1,
                              fontWeight: FontWeight.w900,
                              color: _C.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      e.tagline,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _tone(col),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: 72,
                      height: 4,
                      decoration: BoxDecoration(
                        color: col,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final (label, value) in e.facts)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                        decoration: BoxDecoration(
                          color: _tint(col, 0.10),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: col.withValues(alpha: 0.35), width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.1,
                                color: _tone(col),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              value,
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                                color: _C.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (e.body.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: _rich(e.body, _bodyStyle, boldColor: _tone(col)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB TENTANG
// ─────────────────────────────────────────────────────────────────────────────

class _AboutTab extends StatelessWidget {
  final Animation<double> anim;
  const _AboutTab({required this.anim});

  static const List<(IconData, String, String)> _features = [
    (Icons.translate_rounded, 'Conlang Studio',
    'Pilih doktrin, aksara, fonologi, dan rumpun. Pilihanmu tampil di peta dan memberi efek sepanjang permainan.'),
    (Icons.public_rounded, 'Peta Dunia Hidup',
    'Bahasa menular lewat darat, laut, dan udara, memicu reaksi warga dan krisis di tiap negara.'),
    (Icons.account_tree_rounded, 'Pohon Teknologi',
    'Empat tab dengan 32 simpul yang membentuk strategi penyebaranmu.'),
    (Icons.groups_rounded, 'Bahasa Pesaing',
    'Tujuh blok bahasa yang berkembang sendiri, menekan penuturmu, dan menyerang balik.'),
    (Icons.account_balance_rounded, 'Dewan Politik',
    'Sidang, kaukus, kursi P5, dan landmark kawasan untuk merebut dukungan dunia.'),
    (Icons.smart_toy_rounded, 'Balapan Melawan AI',
    'Riset AI penerjemah terus naik. Selesaikan misimu sebelum bahasamu kehilangan alasan untuk dipelajari.'),
  ];

  static const List<(int, String, IconData)> _stats = [
    (5, 'Doktrin', Icons.flag_rounded),
    (3, 'Aksara', Icons.edit_rounded),
    (3, 'Fonologi', Icons.graphic_eq_rounded),
    (11, 'Rumpun', Icons.account_tree_rounded),
    (32, 'Simpul teknologi', Icons.science_rounded),
    (7, 'Blok bahasa', Icons.language_rounded),
    (5, 'Adidaya P5', Icons.gavel_rounded),
    (8, 'Landmark', Icons.location_city_rounded),
  ];

  Widget _hero(bool wide) {
    Widget line(String s, Color c) => Text(
      s,
      style: TextStyle(
        fontSize: wide ? 52 : 34,
        height: 1.0,
        fontWeight: FontWeight.w900,
        letterSpacing: wide ? 5 : 3,
        color: c,
      ),
    );
    Widget chip(IconData i, String s, Color c) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.5), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(i, size: 15, color: _tone(c)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              s,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: _tone(c),
              ),
            ),
          ),
        ],
      ),
    );

    final text = Column(
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        line(_kGameTitle1, _C.ink),
        const SizedBox(height: 2),
        line(_kGameTitle2, _C.primary),
        const SizedBox(height: 14),
        Container(
          width: 96,
          height: 5,
          decoration: BoxDecoration(
            color: _C.primary,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Rancang bahasa buatanmu, sebarkan ke seluruh dunia, dan menangkan perlombaan sebelum AI penerjemah selesai.',
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: const TextStyle(
            fontSize: 14.5,
            height: 1.5,
            fontWeight: FontWeight.w700,
            color: _C.ink,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          children: [
            chip(Icons.tag_rounded, 'VERSI $_kVersion', _C.primary),
            chip(Icons.videogame_asset_rounded, _kGenre, _C.green),
          ],
        ),
      ],
    );

    final globe = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: AspectRatio(
        aspectRatio: 1,
        child: RepaintBoundary(
          child: CustomPaint(painter: _ObjPainter(_Art.about, _C.primary, anim)),
        ),
      ),
    );

    if (wide) {
      return Row(
        children: [
          Expanded(flex: 6, child: text),
          const SizedBox(width: 24),
          Expanded(flex: 4, child: Center(child: globe)),
        ],
      );
    }
    return Column(children: [globe, const SizedBox(height: 8), text]);
  }

  Widget _panel(String title, IconData icon, Color accent, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: _whiteA(0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: _tone(accent)),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.3,
                  color: _tone(accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _featureTile(
      (IconData, String, String) f, Color accent, double width) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _tint(accent, 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _inkA(0.08), width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Medal(accent: accent, icon: f.$1, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    f.$2,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: _C.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    f.$3,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: _C.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat((int, String, IconData) s, Color accent) {
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        children: [
          Icon(s.$3, size: 20, color: _tone(accent)),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: s.$1.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Text(
              '${v.round()}',
              style: const TextStyle(
                fontSize: 26,
                height: 1.1,
                fontWeight: FontWeight.w900,
                color: _C.ink,
              ),
            ),
          ),
          Text(
            s.$2.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: _tone(accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _tint(_C.primary, 0.16),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: _tone(_C.primary)),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 112,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                k.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: _tone(_C.primary),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                v,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: _C.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const accents = [
      Color(0xFF2B8DBF),
      Color(0xFF6E5FC9),
      Color(0xFFC95C86),
      Color(0xFF3F9468),
      Color(0xFFCF8A1E),
      Color(0xFFD9503F),
    ];
    return ScrollConfiguration(
      behavior: const _DragAnywhere(),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 720;
              final inner = c.maxWidth - 32 - 32 - 4; // padding list + panel + border
              final tileW = wide ? (inner - 12) / 2 - 1 : inner;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: _hero(wide),
                  ),
                  const SizedBox(height: 12),
                  _panel(
                    'TENTANG GIM',
                    Icons.info_outline_rounded,
                    _C.primary,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _rich(
                          '**Linguistic Hegemony** adalah gim strategi simulasi tentang geopolitik bahasa. Kamu menjadi Pencipta Bahasa: merancang bahasa buatan, memilih doktrin, aksara, fonologi, dan rumpun asal, lalu menyebarkannya ke seluruh dunia.',
                          _bodyStyle,
                          boldColor: _tone(_C.primary),
                        ),
                        const SizedBox(height: 10),
                        _rich(
                          'Sepanjang jalan kamu menghadapi bahasa-bahasa besar yang tidak mau mengalah, warga yang protes, krisis, dan AI penerjemah yang terus berkembang. Kamu **menang** bila 65% penduduk dunia fasih berbahasamu, atau empat dari lima adidaya berhasil direbut. Kamu **kalah** bila AI selesai lebih dulu.',
                          _bodyStyle,
                          boldColor: _tone(_C.primary),
                        ),
                      ],
                    ),
                  ),
                  _panel(
                    'FITUR UTAMA',
                    Icons.stars_rounded,
                    _C.amber,
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (int i = 0; i < _features.length; i++)
                          _featureTile(_features[i], accents[i % accents.length], tileW),
                      ],
                    ),
                  ),
                  _panel(
                    'ISI GIM DALAM ANGKA',
                    Icons.bar_chart_rounded,
                    _C.green,
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        for (int i = 0; i < _stats.length; i++)
                          _stat(_stats[i], accents[i % accents.length]),
                      ],
                    ),
                  ),
                  _panel(
                    'INFO PROYEK',
                    Icons.code_rounded,
                    const Color(0xFF6E5FC9),
                    Column(
                      children: [
                        _infoRow(Icons.tag_rounded, 'Versi', _kVersion),
                        _infoRow(Icons.videogame_asset_rounded, 'Genre', _kGenre),
                        _infoRow(Icons.build_rounded, 'Dibangun dengan', _kEngine),
                        _infoRow(Icons.save_rounded, 'Simpan otomatis',
                            'Tiap 5 hari permainan'),
                        if (_kDeveloper.isNotEmpty)
                          _infoRow(Icons.person_rounded, 'Pengembang', _kDeveloper),
                        if (_kContact.isNotEmpty)
                          _infoRow(Icons.mail_rounded, 'Kontak', _kContact),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      'A  Ω  Ж  あ  字  한  ب  अ',
                      style: TextStyle(
                        fontSize: 18,
                        letterSpacing: 4,
                        color: _C.primary.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'Semoga bahasamu menjadi jembatan peradaban!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _C.inkSoft,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}