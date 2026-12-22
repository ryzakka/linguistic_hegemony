import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/map/domain/atlas.dart';
import 'package:linguistic_hegemony/features/map/domain/landmarks.dart';
import 'package:linguistic_hegemony/features/map/presentation/map_miniatures.dart';
import 'package:linguistic_hegemony/features/map/presentation/world_map_view.dart';
import 'package:linguistic_hegemony/features/simulation/data/initial_countries.dart';
import 'package:linguistic_hegemony/features/simulation/domain/institutions.dart';
import 'package:linguistic_hegemony/features/simulation/domain/regional_politics.dart';

const opening = WorldPolitics.january1900;
List<AtlasPin> pins({
  WorldPolitics world = opening,
  AtlasDetail detail = AtlasDetail.cities,
  int year = 1900,
  double zoom = 5,
  String? selected,
  List<Rect> reserved = const [],
}) => layoutMiniatures(
  countries: initialCountries,
  world: world,
  year: year,
  zoom: zoom,
  detail: detail,
  selected: selected,
  project: WorldMapView.latLonToOffset,
  reserved: reserved,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Both atlas sheets decode with nine square slots', () async {
    expect(Miniature.values.length, 18);
    for (final name in ['miniatures', 'landmarks']) {
      final data = await rootBundle.load('assets/atlas/$name.webp');
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final image = (await codec.getNextFrame()).image;
      expect(image.width, image.height);
      expect(image.width % 3, 0);
      image.dispose();
      codec.dispose();
    }
  });

  test('Each featured city can be inspected and has a valid jurisdiction', () {
    for (final e in landmarks.entries) {
      expect(atlas1900, contains(e.key));
      final city = e.value;
      final pin = pins(selected: e.key, year: 1910).first;
      expect(pin.country.id, e.key);
      expect(pin.caption, city.name);
      expect(pin.art, city.art);
      expect(
        pin.bounds.contains(WorldMapView.latLonToOffset(city.lat, city.lon)),
        isTrue,
      );
    }
  });

  test('Conflict art follows the year and preserves the local landmark', () {
    final battle = pins(selected: 'ACE', year: 1903).first;
    expect(battle.art, Miniature.battle);
    expect(battle.conflict, isTrue);
    final calm = pins(selected: 'ACE', year: 1904).first;
    expect(calm.art, Miniature.fortress);
    expect(calm.conflict, isFalse);
    expect(
      pins(detail: AtlasDetail.forces, selected: 'PHL').first.conflict,
      isTrue,
    );
  });

  test('Mobilization, recall and military detail reflect the government', () {
    final active = opening.legislate('GBR', StateOrder.mobilize, 1900);
    final pin = pins(world: active, selected: 'GBR').first;
    expect(pin.art, Miniature.fleet);
    expect(pin.mobilized, isTrue);
    expect(pin.caption, contains(active.government('GBR').strength.toString()));
    final recalled = active.legislate('GBR', StateOrder.standDown, 1900);
    expect(pins(world: recalled, selected: 'GBR').first.art, Miniature.city);
    expect(
      pins(
        world: recalled,
        detail: AtlasDetail.forces,
        selected: 'GBR',
      ).first.art,
      Miniature.fleet,
    );
    expect(
      pins(detail: AtlasDetail.forces, selected: 'DEU').first.art,
      Miniature.army,
    );
  });

  test('Layer, scale and marker clearance control the level of detail', () {
    expect(pins(detail: AtlasDetail.borders), isEmpty);
    expect(pins(zoom: .5).length, lessThan(pins().length));
    final reserved = pins(selected: 'IDN').first.bounds;
    for (final level in [.15, .5, 1.2, 2.5, 6.5]) {
      for (final detail in AtlasDetail.values) {
        final result = pins(zoom: level, detail: detail, reserved: [reserved]);
        final occupied = [reserved];
        for (final pin in result) {
          expect(
            occupied.any((r) => r.overlaps(pin.bounds)),
            isFalse,
            reason: pin.country.id,
          );
          occupied.add(pin.bounds);
        }
      }
    }
  });
}
