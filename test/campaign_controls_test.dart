import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/atlas_art.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/domain/game_state.dart';
import 'package:linguistic_hegemony/features/simulation/domain/language_family.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/game_controller.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/main_game_screen.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/atlas_ui.dart';
import 'package:linguistic_hegemony/features/tech_tree/presentation/tech_tree_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (name, file) in [
      ('Cinzel', 'Cinzel'),
      ('SourceSans', 'SourceSans3'),
    ]) {
      await (FontLoader(
        name,
      )..addFont(rootBundle.load('assets/type/$file.ttf'))).load();
    }
  });

  test(
    'The nine campaign icons and desk painting decode from the bundle',
    () async {
      expect(AtlasObject.values, hasLength(9));
      for (final asset in ['cartographer', 'instruments']) {
        final bytes = await rootBundle.load('assets/atlas/$asset.webp');
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
        final image = (await codec.getNextFrame()).image;
        if (asset == 'instruments') {
          expect(image.width, image.height);
        } else {
          expect(image.height, greaterThan(image.width));
        }
        image.dispose();
        codec.dispose();
      }
    },
  );

  late ProviderContainer scope;
  late GameController ctrl;
  GameState game() => scope.read(gameControllerProvider);
  setUp(() {
    scope = ProviderContainer();
    ctrl = scope.read(gameControllerProvider.notifier);
    ctrl.prepareNewGroup(
      commonwealth: Commonwealth.found(),
      languageName: 'Lingua',
      family: LanguageFamily.austronesian,
      doctrine: LanguageDoctrine.tradePidgin,
      script: WritingScript.phonemicAlphabet,
      phonology: PhonologyStyle.analyticIsolating,
      difficulty: 'Santai',
    );
  });
  tearDown(() => scope.dispose());

  Future<void> render(WidgetTester t, Size size) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: scope,
        child: MaterialApp(theme: atlasTheme, home: const MainGameScreen()),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
  }

  testWidgets(
    'Historical city search and conflict links focus the correct territory',
    (t) async {
      ctrl.selectOriginCountry('DEU');
      await render(t, const Size(390, 844));
      await tap(t, find.byTooltip('Cari wilayah'));
      await t.enterText(find.byType(TextField), 'batavia');
      await t.pump();
      await tap(t, find.byType(ListTile).first);
      await t.pump(const Duration(milliseconds: 400));
      expect(game().selectedCountryId, 'IDN');
      expect(
        t.getCenter(find.byKey(const ValueKey('atlas-IDN'))).dx,
        closeTo(195, 1),
      );
      await tap(t, find.byTooltip('Legenda politik'));
      final aceh = find.widgetWithText(ActionChip, 'Aceh');
      await t.ensureVisible(aceh);
      await tap(t, aceh);
      await t.pump(const Duration(milliseconds: 400));
      expect(game().selectedCountryId, 'ACE');
      expect(
        t.getCenter(find.byKey(const ValueKey('atlas-ACE'))).dx,
        closeTo(195, 1),
      );
      expect(game().isPaused, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
      scope.dispose();
    },
  );

  for (final size in [
    const Size(320, 620),
    const Size(375, 744),
    const Size(640, 320),
    const Size(940, 640),
    const Size(1280, 720),
  ]) {
    testWidgets('Founding, dashboard and agenda at $size', (t) async {
      ctrl.setSpeed(4);
      expect(game().isPaused, isTrue);
      await render(t, size);
      expect(find.textContaining('Pilih markas'), findsOneWidget);
      ctrl.selectOriginCountry('IDN');
      await t.pump();
      expect(find.text('Ajukan delegasi 1905'), findsOneWidget);
      expect(find.text('Politik'), findsOneWidget);
      for (final object in [
        AtlasObject.parliament,
        AtlasObject.gavel,
        AtlasObject.microscope,
        AtlasObject.map,
        AtlasObject.scroll,
        AtlasObject.newspaper,
      ]) {
        expect(
          find.byWidgetPredicate((w) => w is AtlasIcon && w.object == object),
          findsWidgets,
        );
      }
      await tap(t, find.text('Agenda'));
      expect(find.textContaining('Hadiah   ·'), findsOneWidget);
      await tap(t, find.byTooltip('Tutup'));
      expect(game().isPaused, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
      scope.dispose();
    });
  }
  testWidgets('Reading a report suspends and restores the selected speed', (
    t,
  ) async {
    ctrl.selectOriginCountry('IDN');
    await render(t, const Size(1160, 700));
    await tap(t, find.text('2×'));
    expect(game().isPaused, isFalse);
    await tap(t, find.text('Kabar'));
    expect(game().isPaused, isTrue);
    final day = game().currentDate;
    await t.pump(const Duration(seconds: 3));
    expect(game().currentDate, day);
    await tap(t, find.byTooltip('Tutup'));
    expect(game().isPaused, isFalse);
    expect(game().gameSpeed, 2);
    expect(game().currentDate, isNot(day));
    await t.pumpWidget(const SizedBox.shrink());
    scope.dispose();
  });
  testWidgets(
    'Agenda uses actual unlocked routes and goes to the treaty without spending CIP',
    (t) async {
      ctrl.selectOriginCountry('DEU');
      ctrl.councilAction(
        CouncilAction.support,
        game().commonwealth!.proposers.first.id,
      );
      expect(
        scope.read(techTreeProvider.notifier).unlockNode('vec_rail_telegraph'),
        isTrue,
      );
      final funds = game().culturalPoints;
      await render(t, const Size(1280, 720));
      await tap(t, find.text('Agenda'));
      final treaty = find.text('Buka Perwakilan & Izin Niaga').first;
      await t.scrollUntilVisible(
        treaty,
        200,
        scrollable: find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.pump();
      await tap(t, treaty);
      expect(game().selectedCountryId, isNot('DEU'));
      expect(ctrl.checkTreatyUpgrade(game().selectedCountryId!).ok, isTrue);
      expect(game().culturalPoints, funds);
      expect(game().isPaused, isTrue);
      expect(find.text('Gugatan Korpus AI'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      scope.dispose();
    },
  );
  test('Confidential files never publish news or public chronicles', () {
    ctrl.selectOriginCountry('GBR');
    final before = game();
    for (final move in [Move.investigate, Move.protect]) {
      expect(ctrl.politicalAction(move, target: Bloc.order.index), isTrue);
    }
    final after = game();
    expect(after.chronicleLog, before.chronicleLog);
    expect(after.commonwealth!.archive, before.commonwealth!.archive);
    expect(after.newsFeed, before.newsFeed);
    expect(
      after.commonwealth!.life.network.file(Bloc.order),
      FileStatus.protected,
    );
    expect(after.commonwealth!.life.history.first, contains('Jaga rahasia'));
  });

  testWidgets('A counterproposal charges both ledgers only on signature', (
    t,
  ) async {
    ctrl.selectOriginCountry('DEU');
    ctrl.councilAction(
      CouncilAction.support,
      game().commonwealth!.proposers.first.id,
    );
    expect(
      scope.read(techTreeProvider.notifier).unlockNode('vec_rail_telegraph'),
      isTrue,
    );
    expect(ctrl.advanceOfficialStatus('DEU', concede: true), isFalse);
    final target = game().countries.firstWhere(
      (v) => ctrl.checkTreatyUpgrade(v.id, concede: true).ok,
    );
    ctrl.selectCountryForInspection(target.id);
    final price = ctrl.treatyEnvoy(target).concessionCost;
    final terms = ctrl.checkTreatyUpgrade(target.id);
    final offer = ctrl.checkTreatyUpgrade(target.id, concede: true);
    expect(offer.cost, terms.cost - 2);
    final funds = game().culturalPoints;
    final rep = game().commonwealth!.life.reputation;
    await render(t, const Size(1280, 720));
    Future<void> open(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await tap(t, f);
      await t.pumpAndSettle();
    }

    await open(find.text('Politik'));
    await open(find.text('Istana'));
    expect(find.text('GARIS SUKSESI'), findsOneWidget);
    await open(find.text('Kantor'));
    await open(find.text('Kabinet'));
    expect(find.text('DEWAN MENTERI'), findsOneWidget);
    await open(find.text('Kantor'));
    await open(find.text('Diplomasi'));
    await open(find.textContaining('Terima konsesi'));
    await open(find.text('Batal'));
    expect(game().culturalPoints, funds);
    expect(game().commonwealth!.life.reputation, rep);
    await open(find.textContaining('Terima konsesi'));
    await open(find.text('Tanda tangani'));
    expect(
      game().selectedCountry!.officialStatus.index,
      target.officialStatus.index + 1,
    );
    expect(game().commonwealth!.life.reputation, rep - price);
    expect(game().culturalPoints, funds - offer.cost);
    await t.pumpWidget(const SizedBox.shrink());
    scope.dispose();
  });
  test('Digital restrictions only start with the digital era', () {
    ctrl.selectOriginCountry('DEU');
    expect(game().digitalEra, isFalse);
    expect(ctrl.checkTreatyUpgrade('CHN').reason, isNot(contains('Firewall')));
    final future = game().copyWith(currentDate: DateTime(1985));
    ctrl.loadRestoredGame(future, [], 0, [], []);
    expect(game().digitalEra, isTrue);
    expect(ctrl.checkTreatyUpgrade('CHN').reason, contains('Firewall'));
    expect(ctrl.sabotageAiResearch('DEU'), isFalse);
  });
}
