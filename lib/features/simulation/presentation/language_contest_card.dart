import 'package:flutter/material.dart';
import '../domain/country.dart';
import '../domain/rival_language.dart';

/// Warna resmi tiap blok bahasa (dipakai peta, panah, berita, dan kartu ini).
Color rivalBlocColor(LinguaFrancaBloc bloc) {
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

class _Segment {
  final String name;
  final String? tag;
  final double share;
  final Color color;
  const _Segment(this.name, this.share, this.color, {this.tag});
}

/// Kartu "Perebutan Bahasa" untuk dashboard negara: menampilkan pangsa bahasa
/// pemain DAN bahasa-bahasa pesaing yang berpengaruh di negara itu.
///
/// Dirancang ringkas agar muat dalam satu layar tanpa gulir: hanya
/// [_maxRivals] pesaing teratas yang dirinci, sisanya digabung ke "Lainnya".
class LanguageContestCard extends StatelessWidget {
  final Country country;
  final RivalWorld rivals;
  final String languageName;

  const LanguageContestCard({
    super.key,
    required this.country,
    required this.rivals,
    required this.languageName,
  });

  static const int _maxRivals = 5;

  static const Color _ink = Color(0xFF1E293B);
  static const Color _muted = Color(0xFF64748B);
  static const Color _line = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final playerDeep = country.deepFluencyRatio;
    final playerPassive =
    (country.adoptionRatio - playerDeep).clamp(0.0, 1.0).toDouble();

    final segments = <_Segment>[
      _Segment(languageName, playerDeep, const Color(0xFF2E7D32),
          tag: 'fasih'),
      _Segment(languageName, playerPassive, const Color(0xFF9CCC65),
          tag: 'pemula'),
    ];

    final rivalEntries = (rivals.influence[country.id] ?? {})
        .entries
        .where((e) => e.value >= 0.01)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final e in rivalEntries.take(_maxRivals)) {
      final lang = rivals.languages[e.key];
      final isLocal = e.key == LinguaFrancaBloc.indigenous;
      segments.add(_Segment(
        isLocal ? 'Bahasa lokal / nasional' : (lang?.name ?? e.key.label),
        e.value,
        rivalBlocColor(e.key),
        tag: e.key == country.regionalBloc && !isLocal ? 'blok asal' : null,
      ));
    }

    // Pesaing kecil sisanya digabung agar tinggi kartu tetap terkendali.
    final restShare =
    rivalEntries.skip(_maxRivals).fold<double>(0.0, (a, e) => a + e.value);
    if (restShare >= 0.005) {
      segments.add(_Segment('Bahasa lain', restShare, const Color(0xFF94A3B8)));
    }

    final sum = segments.fold(0.0, (a, s) => a + s.share);
    final remainder = 1.0 - sum;
    if (remainder > 0.005) {
      segments.add(
        _Segment('Belum terpapar', remainder, const Color(0xFFCBD5E1)),
      );
    }
    final scale = sum > 1.0 ? sum : 1.0;
    final visible = segments.where((s) => s.share >= 0.005).toList();

    // Siapa yang unggul?
    final topBloc = rivals.dominantBloc(country.id);
    final topInfluence = rivals.dominantInfluence(country.id);
    final diff = playerDeep - topInfluence;
    final String verdict;
    final Color verdictColor;
    if (playerDeep < 0.005 && topBloc == null) {
      verdict = 'Belum diperebutkan';
      verdictColor = _muted;
    } else if (diff > 0.05) {
      verdict = '$languageName unggul';
      verdictColor = const Color(0xFF2E7D32);
    } else if (diff < -0.05 && topBloc != null) {
      final n = topBloc == LinguaFrancaBloc.indigenous
          ? 'Bahasa lokal'
          : (rivals.languages[topBloc]?.name ?? topBloc.label);
      verdict = '$n unggul';
      verdictColor = rivalBlocColor(topBloc);
    } else {
      verdict = 'Diperebutkan ketat';
      verdictColor = const Color(0xFFF57C00);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Judul + putusan
        Row(
          children: [
            const Icon(Icons.swap_horiz_rounded,
                size: 15, color: Color(0xFF94A3B8)),
            const SizedBox(width: 5),
            const Expanded(
              child: Text(
                'PEREBUTAN BAHASA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: _muted,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            Flexible(
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: verdictColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border:
                  Border.all(color: verdictColor.withValues(alpha: 0.45)),
                ),
                child: Text(
                  verdict,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: verdictColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Bilah gabungan (stacked bar)
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: SizedBox(
            height: 16,
            child: Row(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0) const SizedBox(width: 1.5),
                  Expanded(
                    flex: ((visible[i].share / scale) * 1000)
                        .round()
                        .clamp(1, 1000)
                        .toInt(),
                    child: Container(color: visible[i].color),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Legenda: 2 kolom bila lebar, 1 kolom bila sempit
        LayoutBuilder(builder: (context, c) {
          const gap = 12.0;
          final twoCols = c.maxWidth >= 360;
          final w = twoCols ? (c.maxWidth - gap) / 2 : c.maxWidth;
          return Wrap(
            spacing: gap,
            runSpacing: 4,
            children: [
              for (final s in visible)
                SizedBox(width: w, child: _LegendRow(segment: s)),
            ],
          );
        }),
        const SizedBox(height: 8),
        const Divider(height: 1, color: _line),
        const SizedBox(height: 6),
        const Text(
          'Pangsa bisa tumpang tindih; bilah dinormalkan ke 100%.',
          style: TextStyle(fontSize: 9.5, color: _muted, height: 1.3),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  final _Segment segment;

  const _LegendRow({required this.segment});

  @override
  Widget build(BuildContext context) {
    final s = segment;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: s.color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            s.tag == null ? s.name : '${s.name} (${s.tag})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: LanguageContestCard._ink,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 46,
          padding: const EdgeInsets.symmetric(vertical: 2.5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: s.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '${(s.share * 100).toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: Color.lerp(s.color, Colors.black, 0.35),
            ),
          ),
        ),
      ],
    );
  }
}