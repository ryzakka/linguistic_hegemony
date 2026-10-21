import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Pencari rute laut.
///
/// Daratan dirasterisasi menjadi grid kasar (1 sel = 6 px peta), lalu rute
/// dicari dengan A* hanya lewat sel air. Peta dianggap melingkar di sumbu-x
/// (Pasifik bisa dilintasi dari tepi kanan ke tepi kiri). Terusan Suez dan
/// Panama dibuka secara manual karena tidak ada di poligon negara.
///
/// Hasil: daftar titik (px peta) yang sudah dihaluskan. Koordinat x boleh
/// keluar dari rentang [0, mapWidth] bila rute melewati tepi peta; pemanggil
/// bertugas menggambar salinan yang digeser.
class SeaRouter {
  SeaRouter._(
      this._land,
      this._near,
      this.mapWidth,
      this.mapHeight,
      this.cols,
      this.rows,
      );

  static const double cell = 6.0;

  /// Terusan [lat, lon] yang dipaksa menjadi air.
  static const List<List<List<double>>> _canals = [
    // Suez
    [
      [31.4, 32.30],
      [30.0, 32.55],
      [28.4, 33.0],
    ],
    // Panama
    [
      [9.6, -79.95],
      [9.35, -79.9],
      [8.95, -79.55],
      [8.6, -79.4],
    ],
  ];

  final Uint8List _land; // 1 = darat
  final Uint8List _near; // 1 = air yang menempel ke darat
  final double mapWidth;
  final double mapHeight;
  final int cols;
  final int rows;
  final Map<String, List<Offset>?> _cache = {};

  static Future<SeaRouter?> build(
      Iterable<Path> countryPaths, {
        required double mapWidth,
        required double mapHeight,
      }) async {
    try {
      final cols = (mapWidth / cell).round();
      final rows = (mapHeight / cell).round();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.scale(cols / mapWidth, rows / mapHeight);
      final paint = Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.fill;
      for (final p in countryPaths) {
        canvas.drawPath(p, paint);
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(cols, rows);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      picture.dispose();
      if (data == null) return null;

      final n = cols * rows;
      final land = Uint8List(n);
      for (int i = 0; i < n; i++) {
        // Sel dianggap darat bila >~43% tertutup; selat sempit tetap terbuka.
        if (data.getUint8(i * 4 + 3) >= 110) land[i] = 1;
      }

      // Buka terusan.
      for (final canal in _canals) {
        for (int s = 0; s < canal.length - 1; s++) {
          final a = canal[s];
          final b = canal[s + 1];
          final ax = (a[1] + 180) / 360 * cols;
          final ay = (90 - a[0]) / 180 * rows;
          final bx = (b[1] + 180) / 360 * cols;
          final by = (90 - b[0]) / 180 * rows;
          const steps = 80;
          for (int i = 0; i <= steps; i++) {
            final x = ax + (bx - ax) * i / steps;
            final y = ay + (by - ay) * i / steps;
            for (int oy = -1; oy <= 1; oy++) {
              for (int ox = -1; ox <= 1; ox++) {
                final cx = (x.floor() + ox) % cols;
                final cy = y.floor() + oy;
                if (cy < 0 || cy >= rows) continue;
                land[cy * cols + cx] = 0;
              }
            }
          }
        }
      }

      // Air yang menempel darat (dikenai penalti agar kapal menjauhi pantai).
      final near = Uint8List(n);
      for (int cy = 0; cy < rows; cy++) {
        for (int cx = 0; cx < cols; cx++) {
          final idx = cy * cols + cx;
          if (land[idx] == 1) continue;
          bool touch = false;
          for (int dy = -1; dy <= 1 && !touch; dy++) {
            final ny = cy + dy;
            if (ny < 0 || ny >= rows) continue;
            for (int dx = -1; dx <= 1; dx++) {
              final nx = (cx + dx + cols) % cols;
              if (land[ny * cols + nx] == 1) {
                touch = true;
                break;
              }
            }
          }
          if (touch) near[idx] = 1;
        }
      }

      return SeaRouter._(land, near, mapWidth, mapHeight, cols, rows);
    } catch (_) {
      return null;
    }
  }

  /// Rute laut dari [from] ke [to] (px peta), atau null bila tidak ada jalur.
  List<Offset>? route(Offset from, Offset to) {
    final key =
        '${from.dx.round()},${from.dy.round()}>${to.dx.round()},${to.dy.round()}';
    if (_cache.containsKey(key)) return _cache[key];
    final result = _compute(from, to);
    _cache[key] = result;
    return result;
  }

  // ── Internal ──────────────────────────────────────────────────────────────

  ({int x, int y}) _cellOf(Offset p) => (
  x: (p.dx / cell).floor().clamp(0, cols - 1).toInt(),
  y: (p.dy / cell).floor().clamp(0, rows - 1).toInt(),
  );

  /// Sel air terdekat dari (cx, cy); offset dikembalikan tanpa pembungkusan x.
  ({int dx, int dy})? _nearestWater(int cx, int cy) {
    for (int r = 0; r <= 70; r++) {
      int bestD = 1 << 30;
      int bdx = 0, bdy = 0;
      bool found = false;
      for (int dy = -r; dy <= r; dy++) {
        final y = cy + dy;
        if (y < 0 || y >= rows) continue;
        for (int dx = -r; dx <= r; dx++) {
          if (max(dx.abs(), dy.abs()) != r) continue;
          final x = ((cx + dx) % cols + cols) % cols;
          final idx = y * cols + x;
          if (_land[idx] == 1) continue;
          final d = dx * dx + dy * dy + (_near[idx] == 1 ? 3 : 0);
          if (d < bestD) {
            bestD = d;
            bdx = dx;
            bdy = dy;
            found = true;
          }
        }
      }
      if (found) return (dx: bdx, dy: bdy);
    }
    return null;
  }

  List<Offset>? _compute(Offset from, Offset to) {
    final sc = _cellOf(from);
    final gc = _cellOf(to);
    final s = _nearestWater(sc.x, sc.y);
    final g = _nearestWater(gc.x, gc.y);
    if (s == null || g == null) return null;

    final sx0 = sc.x + s.dx;
    final sy0 = sc.y + s.dy;
    final gx0 = gc.x + g.dx;
    final gy0 = gc.y + g.dy;
    final startIdx = sy0 * cols + ((sx0 % cols + cols) % cols);
    final goalIdx = gy0 * cols + ((gx0 % cols + cols) % cols);

    final cells = _astar(startIdx, goalIdx);
    if (cells == null) return null;

    // Buka pembungkusan x supaya rute kontinu melewati tepi peta.
    final ux = <double>[sx0.toDouble()];
    final uy = <double>[(cells[0] ~/ cols).toDouble()];
    for (int i = 1; i < cells.length; i++) {
      final px = cells[i - 1] % cols;
      final cx = cells[i] % cols;
      var d = cx - px;
      if (d > cols / 2) d -= cols;
      if (d < -cols / 2) d += cols;
      ux.add(ux.last + d);
      uy.add((cells[i] ~/ cols).toDouble());
    }

    // Sederhanakan dengan garis pandang (menjauhi pantai).
    final keep = <int>[0];
    final last = cells.length - 1;
    int i = 0;
    while (i < last) {
      int j = min(last, i + 80);
      while (j > i + 1 && !_clear(ux[i], uy[i], ux[j], uy[j])) {
        j--;
      }
      keep.add(j);
      i = j;
    }

    var pts = <Offset>[
      for (final k in keep)
        Offset((ux[k] + 0.5) * cell, (uy[k] + 0.5) * cell),
    ];
    pts = _chaikin(pts, 2);

    // Sambungkan titik asli (di darat) ke jalur laut.
    final wrapK = ((pts.last.dx - to.dx) / mapWidth).round();
    final endPt = Offset(to.dx + wrapK * mapWidth, to.dy);
    return [from, ...pts, endPt];
  }

  bool _clear(double x0, double y0, double x1, double y1) {
    final dx = x1 - x0;
    final dy = y1 - y0;
    final steps = (max(dx.abs(), dy.abs()) * 2).ceil() + 1;
    for (int i = 0; i <= steps; i++) {
      final f = i / steps;
      final cx = (((x0 + 0.5 + dx * f).floor()) % cols + cols) % cols;
      final cy = (y0 + 0.5 + dy * f).floor().clamp(0, rows - 1).toInt();
      final idx = cy * cols + cx;
      if (_land[idx] == 1 || _near[idx] == 1) return false;
    }
    return true;
  }

  static List<Offset> _chaikin(List<Offset> p, int iterations) {
    var cur = p;
    for (int it = 0; it < iterations; it++) {
      if (cur.length < 3) break;
      final out = <Offset>[cur.first];
      for (int i = 0; i < cur.length - 1; i++) {
        out.add(Offset.lerp(cur[i], cur[i + 1], 0.25)!);
        out.add(Offset.lerp(cur[i], cur[i + 1], 0.75)!);
      }
      out.add(cur.last);
      cur = out;
    }
    return cur;
  }

  List<int>? _astar(int startIdx, int goalIdx) {
    if (startIdx == goalIdx) return [startIdx];
    final n = cols * rows;
    final g = Float64List(n)..fillRange(0, n, double.infinity);
    final parent = Int32List(n)..fillRange(0, n, -1);
    final closed = Uint8List(n);
    final gx = goalIdx % cols;
    final gy = goalIdx ~/ cols;

    double h(int x, int y) {
      var dx = (x - gx).abs();
      if (dx > cols - dx) dx = cols - dx;
      final dy = (y - gy).abs();
      return max(dx, dy) + 0.4142 * min(dx, dy);
    }

    const dirs = [
      [-1, -1], [0, -1], [1, -1],
      [-1, 0], [1, 0],
      [-1, 1], [0, 1], [1, 1],
    ];

    final heap = _MinHeap();
    g[startIdx] = 0;
    heap.push(h(startIdx % cols, startIdx ~/ cols), startIdx);

    while (heap.isNotEmpty) {
      final cur = heap.pop();
      if (closed[cur] == 1) continue;
      closed[cur] = 1;
      if (cur == goalIdx) break;

      final cx = cur % cols;
      final cy = cur ~/ cols;
      for (final d in dirs) {
        final dx = d[0];
        final dy = d[1];
        final ny = cy + dy;
        if (ny < 0 || ny >= rows) continue;
        final nx = (cx + dx + cols) % cols;
        final ni = ny * cols + nx;
        if (_land[ni] == 1 || closed[ni] == 1) continue;
        if (dx != 0 && dy != 0) {
          // Jangan memotong sudut daratan.
          if (_land[cy * cols + nx] == 1 || _land[ny * cols + cx] == 1) {
            continue;
          }
        }
        final step = (dx != 0 && dy != 0) ? 1.4142 : 1.0;
        final ng = g[cur] + step + (_near[ni] == 1 ? 2.5 : 0.0);
        if (ng < g[ni]) {
          g[ni] = ng;
          parent[ni] = cur;
          heap.push(ng + h(nx, ny), ni);
        }
      }
    }

    if (parent[goalIdx] == -1) return null;
    final out = <int>[];
    var c = goalIdx;
    while (c != -1) {
      out.add(c);
      c = parent[c];
    }
    return out.reversed.toList();
  }
}

class _MinHeap {
  final List<double> _k = [];
  final List<int> _v = [];

  bool get isNotEmpty => _k.isNotEmpty;

  void _swap(int a, int b) {
    final tk = _k[a];
    _k[a] = _k[b];
    _k[b] = tk;
    final tv = _v[a];
    _v[a] = _v[b];
    _v[b] = tv;
  }

  void push(double key, int val) {
    _k.add(key);
    _v.add(val);
    var i = _k.length - 1;
    while (i > 0) {
      final p = (i - 1) >> 1;
      if (_k[p] <= _k[i]) break;
      _swap(p, i);
      i = p;
    }
  }

  int pop() {
    final top = _v[0];
    final lk = _k.removeLast();
    final lv = _v.removeLast();
    if (_k.isNotEmpty) {
      _k[0] = lk;
      _v[0] = lv;
      var i = 0;
      final n = _k.length;
      while (true) {
        final l = 2 * i + 1;
        final r = l + 1;
        var m = i;
        if (l < n && _k[l] < _k[m]) m = l;
        if (r < n && _k[r] < _k[m]) m = r;
        if (m == i) break;
        _swap(i, m);
        i = m;
      }
    }
    return top;
  }
}