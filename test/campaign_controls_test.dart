import 'dart:ui' as ui;
import 'package:linguistic_hegemony/features/map/domain/map_event.dart';
import 'package:linguistic_hegemony/features/simulation/data/campaign_save_storage.dart';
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

  testWidgets('Annual advice only pauses with all political alerts', (t) async {
    ctrl.selectOriginCountry('USA');
    final december = game().copyWith(currentDate: DateTime(1900, 12, 26));
    for (final mode in AutoPause.values) {
      ctrl.loadRestoredGame(december.copyWith(autoPause: mode), [], 0, [], []);
      ctrl.setSpeed(1);
      await t.pump(const Duration(milliseconds: 810));
      expect(game().commonwealth!.sponsor, isNotNull);
      expect(
        game().pauseReason,
        mode == AutoPause.all ? PauseReason.offer : null,
      );
      expect(game().isPaused, mode == AutoPause.all);
    }
    scope.dispose();
  });

  testWidgets('Intrigue stops only once, or stays live with only dilemmas', (
    t,
  ) async {
    ctrl.selectOriginCountry('GBR');
    final december = game().copyWith(
      currentDate: DateTime(1900, 12, 26),
      commonwealth: Commonwealth.found(movement: Movement.party),
    );
    ctrl.loadRestoredGame(december, [], 0, [], []);
    ctrl.setSpeed(2);
    await t.pump(const Duration(milliseconds: 420));
    expect(game().pauseReason, PauseReason.intrigue);
    final id = game().commonwealth!.party.insider;
    expect(ctrl.politicalAction(Move.meet, target: id), true);
    final resolved = game().copyWith(currentDate: DateTime(1901, 12, 26));
    ctrl.loadRestoredGame(resolved, [], 0, [], []);
    ctrl.setSpeed(2);
    await t.pump(const Duration(milliseconds: 420));
    expect(game().commonwealth!.party.plotting, isFalse);
    expect(game().isPaused, isFalse);
    ctrl.loadRestoredGame(december, [], 0, [], []);
    ctrl.setAutoPause(AutoPause.dilemmas);
    ctrl.setSpeed(4);
    await t.pump(const Duration(milliseconds: 210));
    expect(game().commonwealth!.party.plotting, isTrue);
    expect(game().isPaused, isFalse);
    scope.dispose();
  });

  testWidgets('Dilemmas block speed and preserve a simultaneous alert', (
    t,
  ) async {
    ctrl.selectOriginCountry('GBR');
    const choice = DilemmaOption(label: 'Terima', effectSummary: 'Tetap');
    const dilemma = DilemmaEvent(
      id: 'clock',
      title: 'Pilihan',
      description: 'Uji',
      targetCountryId: 'GLOBAL',
      options: [choice],
    );
    ctrl.setSpeed(2);
    final running = game();
    for (final cause in [null, PauseReason.intrigue]) {
      ctrl.loadRestoredGame(
        running.copyWith(activeDilemma: dilemma, pauseReason: cause),
        [],
        0,
        [],
        [],
      );
      ctrl.togglePause();
      ctrl.setSpeed(4);
      await t.pump(const Duration(milliseconds: 500));
      expect(game().currentDate, running.currentDate);
      expect(game().isPaused, true);
      expect(game().gameSpeed, 2);
      ctrl.resolveDilemma(choice);
      expect(game().isPaused, cause != null);
      expect(game().pauseReason, cause);
    }
    scope.dispose();
  });

  test('Save restoration remembers preferences, also handles legacy data', () {
    final data = <String, dynamic>{
      'currentDate': '1900-01-01',
      'playerHubId': 'GBR',
    };
    GameState read() =>
        CampaignSaveStorage.reconstructGameState(data, game().countries);
    expect(read().autoPause, AutoPause.important);
    expect(read().gameSpeed, 1);
    data.addAll({'autoPause': 'unknown', 'gameSpeed': 0});
    expect(read().autoPause, AutoPause.important);
    expect(read().gameSpeed, 1);
    data.addAll({'autoPause': 'dilemmas', 'gameSpeed': 4});
    final restored = read();
    expect(restored.pauseReason, PauseReason.restored);
    expect(restored.autoPause, AutoPause.dilemmas);
    expect(restored.gameSpeed, 4);
  });

  testWidgets('Holding Space changes the campaign clock only once', (t) async {
    ctrl.selectOriginCountry('IDN');
    await render(t, const Size(1160, 700));
    const key = LogicalKeyboardKey.space;
    for (final paused in [false, true]) {
      final before = game().currentDate;
      await t.sendKeyDownEvent(key);
      await t.pump();
      expect(game().isPaused, paused);
      await t.sendKeyRepeatEvent(key);
      await t.pump(const Duration(seconds: 1));
      await t.sendKeyUpEvent(key);
      expect(game().isPaused, paused);
      expect(game().currentDate == before, paused);
    }
    await t.pumpWidget(const SizedBox.shrink());
    scope.dispose();
  });

  testWidgets('Pause ribbon, settings and space bar work on phones', (t) async {
    ctrl.selectOriginCountry('IDN');
    await render(t, const Size(320, 620));
    expect(find.text('Kampanye siap'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('resume-clock')));
    expect(game().isPaused, false);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pump();
    expect(find.text('JEDA MANUAL'), findsOneWidget);
    final date = game().currentDate;
    await tap(t, find.byTooltip('Menu kampanye'));
    await tap(t, find.byKey(const ValueKey('auto-pause')));
    await tap(t, find.text('Hanya dilema').last);
    await tap(t, find.byTooltip('Tutup'));
    expect(game().autoPause, AutoPause.dilemmas);
    expect(game().pauseReason, PauseReason.manual);
    expect(game().currentDate, date);
    await tap(t, find.text('Lanjut 1×'));
    await t.pump(const Duration(seconds: 1));
    expect(game().currentDate.isAfter(date), true);
    expect(find.text('JEDA MANUAL'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
    scope.dispose();
  });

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
