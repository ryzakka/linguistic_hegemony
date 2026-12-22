import 'dart:math';
import 'package:flutter/material.dart';
import '../../simulation/domain/country.dart';
import '../../simulation/domain/regional_politics.dart';
import '../../simulation/presentation/atlas_ui.dart';
import '../../simulation/presentation/atlas_art.dart';
import '../domain/atlas.dart';
import '../domain/landmarks.dart';
import 'map_miniatures.dart';

const _empires = {
  'GBR': 0xffd46e65,
  'FRA': 0xff719fce,
  'DEU': 0xff90a1ad,
  'RUS': 0xff93b572,
  'USA': 0xff80afb7,
  'CHN': 0xffe5bc55,
  'BNL': 0xffe49151,
  'TUR': 0xff59a997,
  'PRT': 0xff87c39b,
  'AUT': 0xffede0aa,
  'ITA': 0xff75ac70,
  'ESP': 0xffe7ac60,
  'JPN': 0xffd8909c,
  'DNK': 0xffbc839d,
  'NOR': 0xff94b6c5,
  'BRA': 0xffa2bc70,
  'MEX': 0xff71b39c,
  'ARG': 0xffa5c8d0,
  'KOR': 0xff9bc4bd,
  'COD': 0xffc9af72,
  'ETH': 0xff9eb477,
  'IRN': 0xffb398bc,
  'AFG': 0xff9cbfb0,
  'THA': 0xffbb8591,
  'SAU': 0xffd5ab76,
  'MAR': 0xffc98263,
  'CHL': 0xffb68980,
};
const _tints = [
  0xffbc8794,
  0xffd4b179,
  0xff93bbab,
  0xffb997bf,
  0xffb8bc85,
  0xffcf9473,
  0xff9bb2c4,
];
Color politicalTint(WorldPolitics world, String id) {
  final power = world.sovereign(id);
  final base = Color(
    _empires[power] ??
        _tints[power.codeUnits.fold(0, (a, b) => a * 31 + b) % _tints.length],
  );
  final ink = Color.lerp(base, const Color(0xffd9b879), .14)!;
  return power == id ? ink : Color.lerp(ink, const Color(0xffffedbf), .23)!;
}

const _short = {
  'RUS': 'Kekaisaran Rusia',
  'USA': 'Amerika Serikat',
  'CAN': 'Kanada',
  'BRA': 'Brasil',
  'AUS': 'Australia',
  'CHN': 'Qing',
  'IND': 'India Britania',
  'IDN': 'Hindia Belanda',
  'SUD': 'Sudan Prancis',
  'ARG': 'Argentina',
  'GRL': 'Greenland',
  'COD': 'Kongo',
  'MEX': 'Meksiko',
  'DEU': 'Jerman',
  'ESP': 'Spanyol',
  'FRA': 'Prancis',
  'TUR': 'Utsmani',
  'IRN': 'Persia',
  'AUT': 'Austria-Hungaria',
  'EGY': 'Mesir',
  'GBR': 'Britania',
  'SDN': 'Sudan',
  'DZA': 'Aljazair',
  'ETH': 'Etiopia',
  'JPN': 'Jepang',
  'PER': 'Peru',
  'VEN': 'Venezuela',
  'COL': 'Kolombia',
  'ZAF': 'Tanjung',
  'NOR': 'Swedia–Norwegia',
  'TZA': 'Afrika Timur Jerman',
  'KAZ': 'Turkestan',
  'KOR': 'Korea',
  'VNM': 'Indochina',
  'LBY': 'Tripolitania',
  'GNG': 'Nugini Jerman',
};

/// The minimum spacing is in screen pixels, independent of the zoom level.
/// Place the largest powers first, then fill gaps with regional labels.
void drawPoliticalLabels(
  Canvas canvas,
  List<Country> countries,
  double zoom,
  WorldPolitics world,
  String? selected,
  Offset Function(double, double) project,
  List<Rect> clearances,
) {
  final used = [for (final r in clearances) r.inflate(2 / zoom)];
  final chart = Rect.fromPoints(project(90, -180), project(-90, 180));
  bool free(Rect r) =>
      chart.contains(r.topLeft) &&
      chart.contains(r.bottomRight) &&
      !used.any((b) => b.overlaps(r));
  final lookup = {for (final c in countries) c.id: c};
  for (final id in {?selected, ..._short.keys, ...lookup.keys}) {
    final c = lookup[id];
    if (c == null) continue;
    final big = const {'RUS', 'USA', 'CAN', 'BRA', 'AUS', 'CHN'}.contains(id);
    final small = !_short.containsKey(id);
    if (small && zoom < 1.05) continue;
    if (!big &&
        zoom < .4 &&
        !const {'IND', 'IDN', 'COD', 'MEX', 'GRL', 'ARG', 'SUD'}.contains(id)) {
      continue;
    }
    final point = id == 'AUS' && zoom < 1.2
        ? project(-25, 134)
        : project(c.labelCoord[0], c.labelCoord[1]);
    final independent = world.of(id).independentSince != null;
    final name = independent || zoom > 2.2 || (id == 'AUS' && zoom >= 1.2)
        ? c.name
        : _short[id] ?? c.name;
    final size =
        (big
            ? 16.0
            : small
            ? 10.0
            : 12.5) /
        pow(zoom, .8);
    final style = TextStyle(
      fontFamily: 'Cinzel',
      fontWeight: FontWeight.w800,
      fontSize: size,
      letterSpacing: size * (big ? .18 : .042),
      color: const Color(0xff30271e),
    );
    TextPainter label(TextStyle style) => TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(text: name.toUpperCase(), style: style),
    )..layout();
    final text = label(style);
    final anchor = point.translate(0, id == selected ? -21 / zoom : 0);
    final centered = Rect.fromCenter(
      center: anchor,
      width: text.width,
      height: text.height,
    );
    // Try the edge of the obstruction instead of applying a fixed offset
    // that could leave a name under a tall piece or beyond the chart frame.
    Rect? area = free(centered) ? centered : null;
    if (area == null) {
      for (final r in clearances.where(
        (r) => r.inflate(2 / zoom).overlaps(centered),
      )) {
        for (final top in [
          r.top - text.height - 4 / zoom,
          r.bottom + 4 / zoom,
        ]) {
          final candidate = centered.shift(Offset(0, top - centered.top));
          if (free(candidate)) {
            area = candidate;
            break;
          }
        }
        if (area != null) break;
      }
    }
    if (area != null) {
      used.add(area.inflate(5 / zoom));
      final halo = label(
        style.copyWith(
          foreground: Paint()
            ..color = const Color(0xc0ffeabe)
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 2.2 / zoom,
        ),
      );
      halo.paint(canvas, area.topLeft);
      halo.dispose();
      text.paint(canvas, area.topLeft);
    }
    text.dispose();
  }
}

class MapReadout extends StatelessWidget {
  const MapReadout({
    super.key,
    required this.country,
    required this.year,
    required this.world,
    this.open,
    this.detail = AtlasDetail.cities,
  });
  final Country country;
  final AtlasDetail detail;
  final int year;
  final WorldPolitics world;
  final VoidCallback? open;
  @override
  Widget build(BuildContext context) {
    final c = country;
    final politics = world.of(c.id);
    final power = world.sovereign(c.id);
    final rule = power != c.id && atlas1900[c.id]?.controller != null;
    final status = world.jurisdiction(c, year);
    final conflict = politics.conflict(year);
    final city = landmarks[c.id];
    final military = detail == AtlasDetail.forces;
    final gov = world.government(c.id);
    final art = military
        ? militarySymbol(gov)
        : conflict
        ? Miniature.battle
        : gov.mobilized
        ? militarySymbol(gov)
        : city?.art;
    return Frame(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: open,
      child: Row(
        children: [
          Container(width: 5, height: 40, color: politicalTint(world, c.id)),
          if (art != null && detail != AtlasDetail.borders) ...[
            const SizedBox(width: 8),
            AtlasBezel(
              size: 49,
              accent: conflict ? coral : politicalTint(world, c.id),
              child: MapPiece(art, size: 37),
            ),
          ],
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  style: display(15, brass),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (military)
                  Text(
                    '${gov.base.forces.label} · Kesiapan ${gov.strength}',
                    style: const TextStyle(fontSize: 13, color: ivory),
                  )
                else if (detail == AtlasDetail.cities && city != null)
                  Text(
                    city.name,
                    style: const TextStyle(fontSize: 14, color: jade),
                  ),
                if (!military)
                  Text(
                    status,
                    style: const TextStyle(fontSize: 13, color: ivory),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (rule || conflict || military || gov.mobilized)
                  Text(
                    [
                      if (gov.mobilized)
                        'Mobilisasi'
                      else if (military)
                        'Siaga',
                      if (rule && !military) 'Otonomi ${politics.selfRule}%',
                      if (conflict) 'Konflik hingga ${politics.warUntil}',
                    ].join('   ·   '),
                    style: TextStyle(
                      fontSize: 12,
                      color: conflict ? coral : jade,
                    ),
                  ),
              ],
            ),
          ),
          if (open != null) const Icon(Icons.chevron_right, color: brass),
        ],
      ),
    );
  }
}

Future<Country?> showPoliticalKey(
  BuildContext context,
  WorldPolitics world, {
  required List<Country> countries,
  required int year,
}) {
  final conflicts = countries
      .where((c) => world.of(c.id).conflict(year))
      .toList();
  return showDialog<Country>(
    context: context,
    builder: (ctx) => Dialog(
      child: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Frame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const AtlasIcon(AtlasObject.map, size: 32),
                    const SizedBox(width: 10),
                    Expanded(child: heading('Peta politik', size: 21)),
                    CloseButton(onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const Text(
                  'Warna menandai penguasa. Arsiran menunjukkan koloni, protektorat, atau wilayah dalam administrasi asing. Wilayah merdeka mendapat warna sendiri.',
                ),
                const Divider(height: 24),
                if (conflicts.isNotEmpty) ...[
                  caption('Konflik aktif · ${conflicts.length} wilayah'),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final country in conflicts)
                        ActionChip(
                          avatar: const MapPiece(Miniature.battle, size: 22),
                          label: Text(
                            country.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onPressed: () => Navigator.pop(ctx, country),
                        ),
                    ],
                  ),
                  const Divider(height: 24),
                ],
                caption('Detail peta'),
                const SizedBox(height: 8),
                for (final (art, text) in const [
                  (
                    Miniature.city,
                    'Perbesar peta untuk melihat kota dan ketuk miniatur untuk memilih wilayah.',
                  ),
                  (
                    Miniature.battle,
                    'Pedang bersilang menandai konflik aktif. Pilih nama wilayah dalam legenda untuk mendekati lokasi konflik.',
                  ),
                  (
                    Miniature.fleet,
                    'Pilih Kekuatan militer lewat tombol miniatur. Kapal, pasukan, dan benteng mewakili armada, angkatan darat, dan garnisun.',
                  ),
                  (
                    Miniature.army,
                    'Angka menunjukkan kesiapan pemerintah. Sorotan emas menandai mobilisasi. Posisi unit bersifat simbolis.',
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        MapPiece(art),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            text,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 24),
                Wrap(
                  runSpacing: 10,
                  children: [
                    for (final id in _empires.keys.take(15))
                      SizedBox(
                        width: 175,
                        child: Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              color: politicalTint(world, id),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _short[id] ?? atlas1900[id]!.name,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const Divider(height: 24),
                const Text(
                  'Pilih wilayah untuk melihat statusnya. Garis emas menandai pilihan, garis merah menandai konflik atau penutupan batas.',
                ),
                const SizedBox(height: 10),
                const Text(
                  'Rekonstruksi 1 Januari 1900. Batas sengketa dan kendali pedalaman disederhanakan. Geografi Natural Earth dan relief NOAA ETOPO1.',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
