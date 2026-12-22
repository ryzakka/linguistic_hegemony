import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/domain/language_family.dart';
import 'package:linguistic_hegemony/features/simulation/domain/game_state.dart';
import 'package:linguistic_hegemony/features/simulation/domain/regional_politics.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/atlas_ui.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/politics_screen.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/political_art.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/game_controller.dart';

const free = Constituency();
const colony = Constituency(dependent: true);
Commonwealth reload(Commonwealth c) =>
    Commonwealth.fromJson(jsonDecode(jsonEncode(c.toJson())));
Commonwealth campaign([int last = 1904]) {
  var c = Commonwealth.found(
    movement: Movement.party,
    origin: Origin.workers,
    creed: Creed.socialist,
  );
  c = c.pursue(Move.run, free).pursue(Move.organize, free);
  for (int y = 1901; y <= last; y++) {
    c = c.advance(y).pursue(Move.organize, free);
  }
  c = c.pursue(Move.pact, free, target: 1);
  return c;
}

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
  test('Political art decodes from the bundled sheets', () async {
    expect(Bloc.values, hasLength(9));
    expect(Power.values, hasLength(8));
    expect(PoliticalScene.values, hasLength(4));
    for (final sheet in [
      'leaders',
      'leaders_east',
      'powers',
      'factions',
      'politics',
      'chambers',
      'intrigue',
    ]) {
      final data = await rootBundle.load('assets/atlas/$sheet.webp');
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final image = (await codec.getNextFrame()).image;
      if (sheet == 'chambers' || sheet == 'intrigue') {
        expect(image.width / image.height, 1.5);
      } else if (sheet == 'politics') {
        expect(image.width / image.height, closeTo(16 / 9, .02));
      } else {
        expect(image.width, image.height);
        expect(image.width % 3, 0);
      }
      image.dispose();
      codec.dispose();
    }
  });
  test(
    'Joining leaves control with the secretary even when the chair changes',
    () {
      final c = Commonwealth.found(
        joinExisting: true,
        charter: Charter.founder,
      );
      expect(c.player.id, 0);
      expect(c.board[1], 0);
      expect(c.leader.id, 1);
      expect(c.lifetime, false);
      expect(reload(c).advance(1910).player.id, 0);
    },
  );
  test('A named sponsor remembers a broken promise through the election', () {
    final c = Commonwealth.found().advance(1902);
    final speaker = c.sponsor!;
    final pledged = reload(c.pursue(Move.promise, free));
    expect(pledged.life.actions, 2);
    expect(pledged.sponsor!.id, speaker.id);
    expect(pledged.blocked(Move.decline, free), isNotNull);
    final ignored = c.advance(1905);
    final broken = pledged.advance(1905);
    expect(broken.life.reputation, ignored.life.reputation - 12);
    expect(broken.people[speaker.id].memories, contains(contains('dilanggar')));
    expect(broken.sponsor, isNull);
  });
  test(
    'Annual action budget, political resources and election survive save',
    () {
      final start = Commonwealth.found();
      final c = start.pursue(Move.run, free).pursue(Move.organize, free);
      expect(start.life.running, false);
      expect(c.life.actions, 0);
      expect(c.life.money, start.life.money - 190);
      expect(
        c.life.power(Power.party),
        greaterThan(start.life.power(Power.party)),
      );
      expect(() => c.pursue(Move.teach, free), throwsStateError);
      final restored = reload(c);
      expect(restored.advance(1906).toJson(), c.advance(1906).toJson());
      expect(restored.advance(1901).life.actions, 2);
    },
  );
  test('President, parliament and opposition keep the same individual', () {
    final c = campaign();
    final winner = c.advance(1905);
    expect(winner.life.seats, greaterThanOrEqualTo(51));
    expect(winner.life.office, Office.president);
    expect(winner.ruler!.id, winner.player.id);
    final retired = winner.pursue(Move.resign, free);
    expect(retired.life.office, Office.opposition);
    expect(retired.player.id, 0);
    expect(retired.ruler!.id, isNot(retired.player.id));
    expect(retired.blocked(Move.labor, free), isNotNull);
    expect(retired.pursue(Move.run, free).life.running, true);
    final failed = Commonwealth.found()
        .pursue(Move.run, free)
        .advance(
          1905,
          district: const Constituency(tension: 100, crisis: true),
        );
    expect(failed.life.office, Office.opposition);
    expect(failed.player.id, 0);
    expect(failed.ruler!.id, isNot(failed.player.id));
  });
  test('Colonial mandates unlock negotiation, not the presidency', () {
    final c = campaign().advance(1905, district: colony);
    expect(c.life.office, Office.deputy);
    expect(c.blocked(Move.autonomy, colony), isNull);
    expect(c.blocked(Move.takeover, colony), isNotNull);
    expect(c.blocked(Move.schools, colony), isNotNull);
    final coalition = c.pursue(
      Move.pact,
      colony,
      target: c.partners.firstWhere((p) => c.loyalty(p) >= 55).id,
    );
    final cabinet = coalition.pursue(Move.cabinet, colony);
    expect(cabinet.life.governs, true);
    expect(cabinet.life.executive, false);
    final map = WorldPolitics.january1900.enact(
      'IDN',
      autonomy: 15,
      tension: 8,
    );
    expect(map.of('IDN').selfRule, 15);
    expect(map.administered('IDN'), true);
    expect(map.enact('IDN', recognize: 1948).sovereign('IDN'), 'IDN');
  });
  test('Retirement carries a fraction of wealth and no office', () {
    var c = campaign().advance(1927);
    final heir = c.successors.firstWhere((p) => p.parent == 0);
    c = c.pursue(Move.heir, free, target: heir.id);
    final successor = reload(c).pursue(Move.retire, free);
    expect(successor.life.office, Office.citizen);
    expect(successor.life.seats, 0);
    expect(successor.life.generations, 2);
    expect(successor.player.id, heir.id);
    expect(successor.life.money, (c.life.money * .7).round());
    expect(successor.life.running, false);
    expect(successor.life.ally, isNull);
    expect(successor.life.heir, isNull);
  });
  test(
    'Death and migration from old saves always give control to a living adult',
    () {
      var c = Commonwealth.found(age: 70);
      for (var y = 1901; y < 2040; y++) {
        c = c.advance(y);
        expect(c.player.alive, true);
        expect(c.player.age(y), greaterThanOrEqualTo(18));
        expect(
          c.life.actor,
          c.life.executive ? c.life.head : isNot(c.life.head),
        );
      }
      expect(c.life.generations, greaterThan(2));
      final legacy = c.toJson()..remove('life');
      final migrated = Commonwealth.fromJson(legacy);
      expect(migrated.player.alive, true);
      expect(reload(migrated).toJson(), migrated.toJson());
    },
  );
  test('Personal goals remain completed after spending money', () {
    var c = Commonwealth.found(
      origin: Origin.merchants,
      movement: Movement.company,
      ambition: Ambition.industry,
    );
    for (int year = 1900; year <= 1905; year++) {
      c = c.advance(year).pursue(Move.enterprise, free);
    }
    c = c.advance(1920);
    expect(c.life.achieved(Ambition.industry), true);
    expect(
      reload(c).pursue(Move.teach, free).life.achieved(Ambition.industry),
      true,
    );
  });
  testWidgets('Public ballot pauses the map, changing policy requires office', (
    t,
  ) async {
    final scope = ProviderContainer();
    try {
      final ctrl = scope.read(gameControllerProvider.notifier);
      GameState game() => scope.read(gameControllerProvider);
      ctrl.prepareNewGroup(
        commonwealth: Commonwealth.found(),
        languageName: 'Lingua',
        family: LanguageFamily.austronesian,
        doctrine: LanguageDoctrine.tradePidgin,
        script: WritingScript.phonemicAlphabet,
        phonology: PhonologyStyle.analyticIsolating,
        difficulty: 'Santai',
      );
      ctrl.selectOriginCountry('USA');
      expect(ctrl.politicalAction(Move.schools), false);
      final current = game().copyWith(
        commonwealth: campaign(1903),
        currentDate: DateTime(1903, 12, 26),
      );
      ctrl.loadRestoredGame(current, [], 0, [], []);
      ctrl.setSpeed(1);
      await t.pump(const Duration(milliseconds: 850));
      expect(game().currentDate.year, 1904);
      expect(game().isPaused, true);
      expect(game().commonwealth!.life.office, Office.president);
      final elected = game();
      final cash = elected.world.government('USA').cash;
      expect(ctrl.politicalAction(Move.works), true);
      expect(game().world.government('USA').cash, cash - 24);
      expect(game().commonwealth!.life.money, elected.commonwealth!.life.money);
      expect(ctrl.politicalAction(Move.works), false);
      ctrl.loadRestoredGame(elected, [], 0, [], []);
      final pedagogy = game().globalPedagogy;
      expect(ctrl.politicalAction(Move.schools), true);
      expect(game().world.of('USA').policy, LanguagePolicy.plural);
      expect(game().globalPedagogy, pedagogy + 4);
      expect(ctrl.politicalAction(Move.schools), false);
      expect(ctrl.politicalAction(Move.resign), true);
      expect(game().commonwealth!.life.office, Office.opposition);
      expect(game().commonwealth!.player.id, 0);
    } finally {
      scope.dispose();
    }
  });
  test('A kept promise gives an electoral benefit and is archived', () {
    var c = Commonwealth.found(
      origin: Origin.merchants,
    ).pursue(Move.pact, free, target: 2).advance(1902);
    expect(c.demand, Power.economy);
    final sponsor = c.sponsor!;
    final initiative = Move.values.firstWhere((m) => m.power == c.demand);
    c = c.pursue(Move.promise, free);
    for (var y = 1902; y < 1905; y++) {
      c = c.advance(y).pursue(initiative, free);
    }
    final outcome = reload(c).advance(1905);
    expect(outcome.people[sponsor.id].memories, contains(contains('dipenuhi')));
    expect(outcome.life.reputation, c.life.reputation + 8);
  });
  for (final size in [
    const Size(320, 640),
    const Size(640, 320),
    const Size(1280, 720),
  ]) {
    testWidgets('Political desk and action confirmation at $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.reset);
      final scope = ProviderContainer();
      try {
        final ctrl = scope.read(gameControllerProvider.notifier);
        GameState game() => scope.read(gameControllerProvider);
        ctrl.prepareNewGroup(
          commonwealth: Commonwealth.found(),
          languageName: 'Lingua',
          family: LanguageFamily.austronesian,
          doctrine: LanguageDoctrine.tradePidgin,
          script: WritingScript.phonemicAlphabet,
          phonology: PhonologyStyle.analyticIsolating,
          difficulty: 'Santai',
        );
        ctrl.selectOriginCountry('IDN');
        final original = game().commonwealth!.life.money;
        await t.pumpWidget(
          UncontrolledProviderScope(
            container: scope,
            child: MaterialApp(theme: atlasTheme, home: const PoliticsScreen()),
          ),
        );
        await t.pumpAndSettle();
        Future<void> tap(String text) async {
          final f = find.text(text).first;
          await t.ensureVisible(f);
          await t.pumpAndSettle();
          await t.tap(f);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }

        await tap('Dewan');
        expect(find.text('Gelar pemungutan suara'), findsOneWidget);
        await tap('Batasi jam kerja pabrik');
        await tap('Gelar pemungutan suara');
        await tap('Batal');
        await tap('Kantor');
        await tap('Administrasi');
        expect(find.text('PEJABAT DAERAH'), findsOneWidget);
        await tap('Kantor');
        await tap('Diplomasi');
        expect(find.text('Mitra perundingan'), findsOneWidget);
        await tap('Kantor');

        // The semicircle needs space around its central seat count.
        final benches = find.ancestor(
          of: find.text('POIN'),
          matching: find.byWidgetPredicate(
            (w) => w is Stack && w.alignment == Alignment.bottomCenter,
          ),
        );
        expect(t.getSize(benches).width, greaterThanOrEqualTo(220));

        await tap('Ajukan delegasi');
        expect(game().commonwealth!.life.running, false);
        await tap('Putuskan');
        expect(game().commonwealth!.life.money, original - 120);
        expect(game().commonwealth!.life.running, true);
        await t.pump(const Duration(seconds: 3));
        await tap('Pengaruh');
        for (final move in [
          Move.enterprise,
          Move.organize,
          Move.military,
          Move.print,
          Move.teach,
          Move.festival,
          Move.assembly,
          Move.meet,
        ]) {
          final card = find.byKey(ValueKey(move.power!));
          expect(
            find.descendant(of: card, matching: find.text(move.title)),
            findsOneWidget,
          );
          final seal = t.widget<PowerSeal>(
            find.descendant(of: card, matching: find.byType(PowerSeal)),
          );
          expect(seal.power, move.power);
        }
        await tap('Terbitkan surat kabar');
        await tap('Batal');
        await tap('Faksi');
        expect(find.text('Temui pemimpin'), findsOneWidget);
        expect(find.text('Sepakati tuntutan'), findsOneWidget);
        expect(find.byType(LeaderPortrait), findsOneWidget);
        await tap('Temui pemimpin');
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(LeaderPortrait),
          ),
          findsOneWidget,
        );
        await tap('Putuskan');
        expect(game().commonwealth!.life.network.trust(Bloc.reform), 60);
        expect(game().commonwealth!.life.money, original - 155);
        await t.pump(const Duration(seconds: 3));
        for (final title in [
          'Koalisi',
          'Negara',
          'Dinasti',
          'Ambisi',
          'Karier',
        ]) {
          await tap(title);
        }
        await t.pumpWidget(const SizedBox.shrink());
      } finally {
        scope.dispose();
      }
    });
  }
  for (final size in [const Size(320, 640), const Size(1280, 720)]) {
    testWidgets(
      'Party crisis pauses the map and permits a private intervention at $size',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        addTearDown(t.view.reset);
        final scope = ProviderContainer();
        try {
          final ctrl = scope.read(gameControllerProvider.notifier);
          GameState game() => scope.read(gameControllerProvider);
          ctrl.prepareNewGroup(
            commonwealth: Commonwealth.found(
              movement: Movement.party,
            ).pursue(Move.deferMarriage, free),
            languageName: 'Lingua',
            family: LanguageFamily.austronesian,
            doctrine: LanguageDoctrine.tradePidgin,
            script: WritingScript.phonemicAlphabet,
            phonology: PhonologyStyle.analyticIsolating,
            difficulty: 'Santai',
          );
          ctrl.selectOriginCountry('GBR');
          ctrl.loadRestoredGame(
            game().copyWith(currentDate: DateTime(1900, 12, 26)),
            [],
            0,
            [],
            [],
          );
          ctrl.setSpeed(1);
          await t.pump(const Duration(milliseconds: 850));
          expect(game().commonwealth!.party.plotting, isTrue);
          expect(game().isPaused, isTrue);
          await t.pumpWidget(
            UncontrolledProviderScope(
              container: scope,
              child: MaterialApp(
                theme: atlasTheme,
                home: const PoliticsScreen(),
              ),
            ),
          );
          await t.pumpAndSettle();
          Future<void> tap(String text) async {
            final f = find.text(text).first;
            await t.ensureVisible(f);
            await t.pumpAndSettle();
            await t.tap(f);
            await t.pumpAndSettle();
            expect(t.takeException(), isNull);
          }

          await tap('Intrik');
          expect(find.text('Pertemuan rahasia'), findsOneWidget);
          await tap('Bangun relasi');
          await tap('Putuskan');
          await t.pump(const Duration(seconds: 3));
          expect(game().commonwealth!.plotBlocked, true);
          expect(find.text('ANCAMAN TERKENDALI'), findsOneWidget);
          await tap('Partai');
          expect(find.text('Kongres partai'), findsOneWidget);
          await tap('Pers');
          expect(find.text('Skandal pers'), findsOneWidget);
          await tap('Mosi');
          expect(find.text('Ajukan mosi tidak percaya'), findsOneWidget);
          await tap('Dinasti');
          final proposal = game().commonwealth!.proposal(Move.marryLabor);
          await tap(Move.marryLabor.title);
          expect(find.text(proposal.name), findsOneWidget);
          await tap('Putuskan');
          await t.pump(const Duration(seconds: 3));
          expect(game().commonwealth!.spouse!.name, proposal.name);
          expect(game().commonwealth!.life.actions, 0);
          await t.pumpWidget(const SizedBox.shrink());
        } finally {
          scope.dispose();
        }
      },
    );
  }
  testWidgets('Full AI research and language dominance no longer end play', (
    t,
  ) async {
    final scope = ProviderContainer();
    try {
      final ctrl = scope.read(gameControllerProvider.notifier);
      ctrl.prepareNewGroup(
        commonwealth: Commonwealth.found(),
        languageName: 'Lingua',
        family: LanguageFamily.austronesian,
        doctrine: LanguageDoctrine.tradePidgin,
        script: WritingScript.phonemicAlphabet,
        phonology: PhonologyStyle.analyticIsolating,
        difficulty: 'Normal',
      );
      ctrl.selectOriginCountry('DEU');
      final game = scope.read(gameControllerProvider);
      ctrl.loadRestoredGame(
        game.copyWith(
          aiTranslationProgress: 1,
          countries: [
            for (final c in game.countries)
              c.copyWith(
                fluentSpeakers: (c.totalPopulation * .8).floor(),
                passiveLearners: 0,
              ),
          ],
        ),
        [],
        0,
        [],
        [],
      );
      ctrl.setSpeed(1);
      await t.pump(const Duration(milliseconds: 810));
      final live = scope.read(gameControllerProvider);
      expect(live.globalHegemonyProgress, greaterThan(.65));
      expect(live.status, GameStatus.playing);
      expect(live.currentDate, DateTime(1900, 1, 16));
    } finally {
      scope.dispose();
    }
  });
}
