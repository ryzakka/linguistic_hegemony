import 'package:flutter/material.dart';
import '../../simulation/domain/country.dart';
import '../../simulation/domain/institutions.dart';
import '../../simulation/domain/regional_politics.dart';
import '../../simulation/presentation/atlas_ui.dart';
import '../../simulation/presentation/atlas_art.dart';
import '../domain/landmarks.dart';

enum AtlasDetail {
  cities('Kota dan konflik', Miniature.city),
  forces('Kekuatan militer', Miniature.army),
  borders('Tanpa miniatur', null);

  const AtlasDetail(this.label, this.icon);
  final String label;
  final Miniature? icon;
}

Miniature militarySymbol(Government g) => switch (g.base.forces) {
  Forces.navy => Miniature.fleet,
  Forces.garrison when !g.mobilized => Miniature.fortress,
  _ => Miniature.army,
};

class MapPiece extends StatelessWidget {
  final Miniature art;
  final double size;
  const MapPiece(this.art, {super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final regional = art.index >= 9;
    final tile = art.index % 9;
    // The regional sheet's lower row begins just above the two-thirds line.
    final rows = regional
        ? const [0.0, .333, .642, 1.0]
        : const [0.0, 1 / 3, 2 / 3, 1.0];
    final row = tile ~/ 3;
    final height = size / (rows[row + 1] - rows[row]);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned(
            left: -(tile % 3) * size,
            top: -rows[row] * height,
            width: size * 3,
            height: height,
            child: Image.asset(
              'assets/atlas/${regional ? "landmarks" : "miniatures"}.webp',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    );
  }
}

class AtlasPin {
  final Country country;
  final Miniature art;
  final Rect bounds;
  final String? caption;
  final bool conflict, mobilized;

  const AtlasPin(
    this.country,
    this.art,
    this.bounds,
    this.caption, {
    required this.conflict,
    required this.mobilized,
  });
}

/// Unit figures describe national readiness, not the location of regiments.
/// Place naval symbols by a representative historic port of each fleet.
const _ports = {
  'GBR': (50.72, -1.08),
  'USA': (36.91, -76.35),
  'BNL': (52.97, 4.72),
  'CHL': (-33.04, -71.62),
};

/// Coordinates are in map units. Measure clearance in screen pixels so that
/// the same marks remain legible on the world view and the regional view.
List<AtlasPin> layoutMiniatures({
  required List<Country> countries,
  required WorldPolitics world,
  required int year,
  required double zoom,
  required AtlasDetail detail,
  required String? selected,
  required Offset Function(double, double) project,
  List<Rect> reserved = const [],
}) {
  if (detail == AtlasDetail.borders) return const [];
  final military = detail == AtlasDetail.forces;
  final used = [...reserved];
  final pins = <AtlasPin>[];
  final lookup = {for (final c in countries) c.id: c};
  final ids = <String>{
    ?selected,
    for (final id in world.regions.keys)
      if (world.of(id).conflict(year)) id,
    for (final g in world.governments.values)
      if (g.mobilized) g.id,
    ...landmarks.keys,
    if (military) ...lookup.keys,
  };
  for (final id in ids) {
    final c = lookup[id];
    if (c == null) continue;
    final war = world.of(id).conflict(year);
    final root = world.polity(id);
    final deployed =
        id == root && (world.governments[root]?.mobilized ?? false);
    final important = id == selected || war || deployed;
    final city = landmarks[id];
    if (!important && zoom < .45) continue;
    if (!important && zoom < 1 && !landmarks.keys.take(14).contains(id)) {
      continue;
    }
    if (military && id != root && !war && id != selected) continue;
    if (!military && city == null && !war && !deployed) continue;
    final g = military || deployed ? world.government(id) : null;
    final art = military
        ? militarySymbol(g!)
        : war
        ? Miniature.battle
        : deployed
        ? militarySymbol(g!)
        : city!.art;
    final port = military && art == Miniature.fleet ? _ports[id] : null;
    final center = port != null
        ? project(port.$1, port.$2)
        : !military && city != null
        ? project(city.lat, city.lon)
        : project(c.labelCoord.first, c.labelCoord.last);
    final side =
        (zoom < .8
            ? 24.0
            : zoom < 1.6
            ? 33.0
            : 46.0) +
        (important ? 6 : 0);
    final caption = zoom < 1.55 && !(id == selected && zoom >= .8)
        ? null
        : military || deployed
        ? 'Kesiapan ${g!.strength}'
        : city?.name;
    final width = caption == null
        ? side
        : (caption.length * 6.5 + 12).clamp(side, 135.0);
    var rect = Rect.fromLTWH(
      center.dx - width / (2 * zoom),
      center.dy - side / (2 * zoom),
      width / zoom,
      (side + (caption == null ? 0 : 17)) / zoom,
    );
    if (important && reserved.any((area) => area.overlaps(rect))) {
      // Keep a selected city or battle visible beside the organisation pin.
      final above = rect.shift(Offset(0, -rect.height));
      if (!used.any((area) => area.overlaps(above))) rect = above;
    }
    if (used.any((area) => area.overlaps(rect))) continue;
    used.add(rect.inflate(5 / zoom));
    pins.add(
      AtlasPin(c, art, rect, caption, conflict: war, mobilized: deployed),
    );
  }
  return pins;
}

class MiniatureMarker extends StatelessWidget {
  final AtlasPin pin;
  final double zoom;
  const MiniatureMarker(this.pin, this.zoom, {super.key});

  @override
  Widget build(BuildContext context) {
    final label = pin.caption;
    final width = pin.bounds.width * zoom;
    final size = pin.bounds.height * zoom - (label == null ? 0 : 17);
    return FittedBox(
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  bottom: 0,
                  child: Container(
                    width: size * .88,
                    height: size * .2,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(size),
                      gradient: RadialGradient(
                        radius: 1,
                        colors: [
                          pin.conflict
                              ? const Color(0xff7f2d19)
                              : const Color(0x9044321b),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: pin.conflict
                            ? const Color(0xcede4522)
                            : pin.mobilized
                            ? brass
                            : Colors.black38,
                        blurRadius: 6,
                        spreadRadius: -4,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
                MapPiece(pin.art, size: size),
                if (pin.conflict && pin.art != Miniature.battle)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: MapPiece(Miniature.battle, size: size * .56),
                  ),
              ],
            ),
            if (label != null)
              Container(
                height: 17,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  gradient: pin.conflict
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xff9a412c), Color(0xff4d1a15)],
                        )
                      : railFinish,
                  border: Border.all(
                    color: pin.mobilized || pin.conflict ? ivory : brass,
                    width: .8,
                  ),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'SourceSans',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ivory,
                      height: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AtlasDetailButton extends StatelessWidget {
  final AtlasDetail detail;
  final ValueChanged<AtlasDetail> onSelected;
  const AtlasDetailButton(this.detail, this.onSelected, {super.key});

  @override
  Widget build(BuildContext context) => PopupMenuButton<AtlasDetail>(
    tooltip: 'Detail peta',
    color: pine,
    initialValue: detail,
    onSelected: onSelected,
    itemBuilder: (_) => [
      for (final option in AtlasDetail.values)
        PopupMenuItem(
          value: option,
          child: Row(
            children: [
              if (option.icon != null)
                MapPiece(option.icon!, size: 32)
              else
                const SizedBox(
                  width: 32,
                  child: Icon(Icons.layers_clear, color: brass),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(option.label, style: const TextStyle(color: ivory)),
              ),
              if (detail == option)
                const Icon(Icons.check, color: jade, size: 18),
            ],
          ),
        ),
    ],
    child: SizedBox.square(
      dimension: 36,
      child: Center(
        child: detail.icon == null
            ? const Icon(Icons.layers_outlined, color: brass, size: 20)
            : MapPiece(detail.icon!, size: 27),
      ),
    ),
  );
}
