import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/map/domain/atlas.dart';
import 'package:linguistic_hegemony/features/map/presentation/world_map_view.dart';
import 'package:linguistic_hegemony/features/map/presentation/world_map_controller.dart';
import 'package:linguistic_hegemony/features/map/presentation/political_map.dart';
import 'package:linguistic_hegemony/features/map/presentation/map_miniatures.dart';
import 'package:linguistic_hegemony/features/simulation/domain/game_state.dart';
import 'package:linguistic_hegemony/features/simulation/domain/language_family.dart';
import 'package:linguistic_hegemony/features/simulation/domain/regional_politics.dart';
import 'package:linguistic_hegemony/features/simulation/data/initial_countries.dart';
import 'package:linguistic_hegemony/features/simulation/data/campaign_save_storage.dart';

void main() {
  test(
    'Every region has a unique ID, population and reciprocal land links',
    () {
      expect(initialCountries.length, atlas1900.length);
      expect(initialCountries.map((c) => c.id).toSet(), atlas1900.keys.toSet());
      expect(
        initialCountries.fold<int>(0, (n, c) => n + c.totalPopulation),
        7889260000,
      );
      for (final c in initialCountries) {
        expect(c.totalPopulation, greaterThan(0));
        for (final adjacent in c.neighbors) {
          expect(atlas1900[adjacent]!.neighbors, contains(c.id));
        }
      }
      expect(atlas1900['JPN']!.neighbors, isEmpty);
      expect(atlas1900['AUT']!.neighbors, contains('DEU'));
    },
  );
  test('Controllers and independence change names, status and map colors', () {
    const world = WorldPolitics();
    for (final pair in const {
      'TWN': 'JPN',
      'PHL': 'USA',
      'IDN': 'BNL',
      'CAN': 'GBR',
      'COD': 'COD',
      'KOR': 'KOR',
      'POL': 'RUS',
      'BIH': 'AUT',
      'CMR': 'DEU',
      'IRQ': 'TUR',
      'MMR': 'GBR',
      'PNG': 'GBR',
      'GNG': 'DEU',
      'TRV': 'TRV',
      'OFS': 'OFS',
      'ACE': 'ACE',
      'TZA': 'DEU',
      'VNM': 'FRA',
    }.entries) {
      expect(world.sovereign(pair.key), pair.value);
    }
    const independent = WorldPolitics(
      regions: {
        'IDN': RegionPolitics(independentSince: 1944),
        'IND': RegionPolitics(independentSince: 1938),
      },
    );
    expect(independent.sovereign('IDN'), 'IDN');
    expect(independent.sovereign('BGD'), 'IND');
    expect(
      independent.named(initialCountries.firstWhere((c) => c.id == 'IDN')).name,
      'Indonesia',
    );
    expect(
      politicalTint(independent, 'IDN'),
      isNot(politicalTint(world, 'IDN')),
    );
  });
  test(
    'Legacy speakers partition once across successors; modern saves do not split',
    () {
      final legacy = <String, dynamic>{
        'playerHubId': 'IDN',
        'countries': [
          {
            'id': 'IDN',
            'passiveLearners': 111111,
            'fluentSpeakers': 300,
            'nativeSpeakers': 33,
          },
        ],
      };
      final old = CampaignSaveStorage.reconstructGameState(
        legacy,
        initialCountries,
      );
      expect(old.totalSpeakers, 111444);
      expect(
        old.countries.firstWhere((c) => c.id == 'ACE').totalSpeakers,
        greaterThan(0),
      );
      final game = CampaignSaveStorage.reconstructGameState({
        ...legacy,
        'atlasVersion': 1,
      }, initialCountries);
      expect(game.countries.firstWhere((c) => c.id == 'ACE').totalSpeakers, 0);
      expect(
        game.countries.firstWhere((c) => c.id == 'IDN').totalSpeakers,
        111444,
      );
    },
  );
  test('Opening war zones and the six Australian colonies', () {
    const world = WorldPolitics.january1900;
    for (final k in ['TRV', 'OFS', 'PHL', 'ACE']) {
      expect(world.of(k).conflict(1900), isTrue);
    }
    for (final k in ['AUS', 'QLD', 'SAA', 'WAA', 'VIC', 'TAS']) {
      expect(world.sovereign(k), 'GBR');
      expect(world.administered(k), isTrue);
    }
  });
  test(
    'Small legacy cohorts stay nonnegative and a full region never overflows',
    () {
      final total = initialCountries
          .where((c) => atlas1900[c.id]!.profile == 'AUS')
          .fold<int>(0, (v, c) => v + c.totalPopulation);
      final old = CampaignSaveStorage.reconstructGameState({
        'countries': [
          {
            'id': 'AUS',
            'nativeSpeakers': 17,
            'fluentSpeakers': 1,
            'passiveLearners': total - 18,
            'netDailyChange': -73,
          },
        ],
      }, initialCountries);
      final regions = old.countries.where(
        (c) => atlas1900[c.id]!.profile == 'AUS',
      );
      expect(regions.fold<int>(0, (v, c) => v + c.netDailyChange), -73);
      for (final c in regions) {
        expect(c.totalSpeakers, c.totalPopulation);
        expect(c.fluentSpeakers, greaterThanOrEqualTo(0));
      }
    },
  );
  for (final size in const [Size(1280, 720), Size(640, 320), Size(375, 720)]) {
    testWidgets('Map selection, world reset and political key at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final bridge = WorldMapController();
      addTearDown(bridge.dispose);
      String? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorldMapView(
              mapController: bridge,
              countries: initialCountries,
              playerFamily: LanguageFamily.austronesian,
              bubbles: const [],
              arcs: const [],
              colorMode: MapColorMode.political,
              onCountryTap: (c) => selected = c.id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      Offset screen(double lat, double lon) => MatrixUtils.transformPoint(
        viewer.transformationController!.value,
        WorldMapView.latLonToOffset(lat, lon),
      );
      for (final c in initialCountries) {
        final pos = screen(c.labelCoord.first, c.labelCoord.last);
        expect(bridge.countryAtGlobal(pos)?.id, c.id, reason: c.name);
      }
      for (final (id, lat, lon) in const [
        ('IDN', -6.19, 106.82),
        ('ACE', 5.55, 95.32),
        ('TWN', 25.05, 121.53),
        ('KOR', 37.57, 126.98),
        ('CHN', 47.92, 106.92),
        ('AUT', 48.21, 16.37),
        ('AUT', 50.08, 14.42),
        ('AUT', 50.06, 19.94),
        ('DEU', 48.58, 7.75),
        ('POL', 52.2, 21.01),
        ('COL', 8.98, -79.52),
        ('OFS', -29.1, 26.2),
        ('TRV', -25.74, 28.2),
        ('SDN', 15.6, 32.53),
        ('TUR', 40.65, 22.94),
      ]) {
        expect(
          bridge.countryAtGlobal(screen(lat, lon))?.id,
          id,
          reason: '$lat, $lon',
        );
      }
      final india = initialCountries.firstWhere((c) => c.id == 'IND');
      bridge.focus(india);
      await tester.pumpAndSettle();
      await tester.tapAt(size.center(Offset.zero));
      await tester.pump();
      expect(selected, 'IND');
      Future<void> changeDetail(AtlasDetail detail) async {
        await tester.tap(find.byTooltip('Detail peta'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(detail.label));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<AtlasDetailButton>(find.byType(AtlasDetailButton))
              .detail,
          detail,
        );
        expect(tester.takeException(), isNull);
      }

      await changeDetail(AtlasDetail.forces);
      expect(find.byType(MiniatureMarker), findsWidgets);
      await changeDetail(AtlasDetail.borders);
      expect(find.byType(MiniatureMarker), findsNothing);
      await changeDetail(AtlasDetail.cities);
      await tester.tap(find.byTooltip('Seluruh dunia'));
      await tester.pumpAndSettle();
      expect(
        viewer.transformationController!.value.getMaxScaleOnAxis(),
        lessThan(1),
      );
      await tester.tap(find.byTooltip('Legenda politik'));
      await tester.pumpAndSettle();
      expect(find.text('Peta politik'), findsOneWidget);
    });
  }
}
