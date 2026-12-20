import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/map/domain/atlas.dart';
import 'package:linguistic_hegemony/features/simulation/data/initial_countries.dart';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/domain/institutions.dart';
import 'package:linguistic_hegemony/features/simulation/domain/regional_politics.dart';

const world = WorldPolitics.january1900;
Constituency district(String id) => Constituency(
  government: world.government(id),
  dependent: world.administered(id),
);

Commonwealth contender({bool court = true}) {
  final save = Commonwealth.found().toJson();
  final life = save['life'] as Map;
  life['running'] = true;
  life['reputation'] = 90;
  life['power'] = [
    for (final p in Power.values)
      !court && (p == Power.army || p == Power.network) ? 10 : 90,
  ];
  return Commonwealth.fromJson(save);
}

void main() {
  test(
    'A new constitution ends incompatible executive mandates immediately',
    () {
      final d = district('CAN');
      final regional = contender().advance(1905, district: d);
      expect(regional.life.office, Office.regional);
      final free = world.enact('CAN', recognize: 1905).government('CAN');
      final updated = regional.underCharter(free);
      expect(updated.life.office, Office.deputy);
      expect(updated.life.actor, regional.life.actor);
      expect(updated.life.seats, regional.life.seats);
      expect(updated.ruler, isNull);
      expect(
        updated.blocked(Move.levy, Constituency(government: free)),
        isNotNull,
      );
    },
  );

  test('A palace can concede reform under pressure without a player order', () {
    final g = Government.fromJson(
      'DEU',
      world.government('DEU').toJson()..['legitimacy'] = 24,
    );
    Government session(bool managed) => g.advance(
      1903,
      war: false,
      blockade: false,
      crisis: true,
      tension: 60,
      managed: managed,
      transfers: 0,
      market: 0,
    );
    expect(session(false).regime, Regime.crown);
    expect(session(true).regime, Regime.imperial);
  });

  test(
    'Every atlas region has a compatible regime and a reachable session',
    () {
      expect(atlas1900.length, 166);
      expect(
        foundations.keys.toSet(),
        atlas1900.keys.map(world.polity).toSet(),
      );
      for (final id in atlas1900.keys) {
        final g = world.government(id);
        expect(g.regime.dependent, world.administered(id), reason: id);
        expect(g.due(g.nextSession(1900)), isTrue, reason: id);
        expect(g.nextSession(g.first), g.first + g.term);
        expect(g.charter, isNotEmpty);
      }
    },
  );
  test('A majority gives different offices under different constitutions', () {
    for (final (id, year, office) in [
      ('USA', 1904, Office.president),
      ('GBR', 1906, Office.premier),
      ('DEU', 1903, Office.chancellor),
      ('FRA', 1902, Office.premier),
      ('RUS', 1903, Office.chief),
      ('CAN', 1905, Office.regional),
      ('CHE', 1902, Office.director),
      ('IDN', 1905, Office.deputy),
    ]) {
      final d = district(id);
      final before = contender().advance(year - 1, district: d);
      expect(before.life.office, Office.citizen, reason: id);
      final elected = before.advance(year, district: d);
      expect(elected.life.office, office, reason: id);
      expect(elected.life.actor, before.life.actor);
      if (d.regime.local) expect(elected.ruler, isNull);
    }
  });
  test(
    'Imperial veto and an opposition coalition can force a parliamentary charter',
    () {
      final d = district('DEU');
      final member = contender(court: false).advance(1903, district: d);
      expect(member.life.seats, greaterThanOrEqualTo(60));
      expect(member.life.office, Office.deputy);
      expect(member.blocked(Move.constitution, d), isNotNull);
      final partner = member.partners.firstWhere(
        (p) => member.loyalty(p) >= 55,
      );
      final coalition = member.pursue(Move.pact, d, target: partner.id);
      expect(coalition.blocked(Move.constitution, d), isNull);
      final next = coalition.pursue(Move.constitution, d);
      final changed = world.legislate('DEU', StateOrder.constitution, 1903);
      final g = changed.government('DEU');
      expect(g.regime, Regime.crown);
      expect(g.sovereign, 'Wilhelm II');
      expect(g.cash, d.government!.cash - 20);
      expect(g.nextSession(1903), 1907);
      expect(
        next.advance(1907, district: Constituency(government: g)).life.office,
        Office.premier,
      );
      expect(world.government('DEU').regime, Regime.imperial);
      expect(
        () => changed.legislate('DEU', StateOrder.constitution, 1904),
        throwsStateError,
      );
    },
  );
  test(
    'Royal succession changes court legitimacy without replacing the player',
    () {
      final w = world.advance(1901, 12, initialCountries);
      final g = w.government('GBR');
      expect(g.sovereign, 'Edward VII');
      expect(g.legitimacy, lessThan(world.government('GBR').legitimacy));
      expect(w.government('CAN').sovereign, g.sovereign);
      expect(w.events.any((event) => event.contains('Victoria')), true);
      expect(world.government('GBR').sovereign, 'Victoria');
    },
  );
  test(
    'Public spending is gated, finite and separate from personal wealth',
    () {
      final d = district('USA');
      expect(Commonwealth.found().blocked(Move.works, d), isNotNull);
      final elected = contender().advance(1904, district: d);
      final next = elected.pursue(Move.works, d);
      expect(next.life.money, elected.life.money);
      expect(next.life.actions, 1);
      final g = d.government!;
      final works = g.apply(StateOrder.works, 1904);
      expect(works.output, g.output + 12);
      expect(works.cash, g.cash - 24);
      final raised = works.apply(StateOrder.levy, 1904);
      expect(raised.legitimacy, works.legitimacy - 10);
      expect(raised.personalIncome, lessThan(works.personalIncome));
      expect(raised.apply(StateOrder.relief, 1905).levy, works.levy);
      expect(elected.pursue(Move.levy, d).blocked(Move.relief, d), isNotNull);
      final poor = world.government('ACE').apply(StateOrder.works, 1900);
      expect(() => poor.apply(StateOrder.works, 1901), throwsStateError);
    },
  );
  test('War, demobilization and trade disruption affect the balance sheet', () {
    final g = world.government('GBR');
    Government step(
      Government cabinet, {
      bool war = false,
      bool blocked = false,
    }) => cabinet.advance(
      1901,
      war: war,
      blockade: blocked,
      crisis: false,
      tension: 10,
      managed: true,
      transfers: 0,
      market: 0,
    );
    final peace = step(g);
    final blockade = step(g, blocked: true);
    expect(blockade.cash, peace.cash - g.base.economy.exposure);
    expect(blockade.output, lessThan(peace.output));
    final army = g.apply(StateOrder.mobilize, 1900);
    final atWar = step(army, war: true);
    expect(atWar.fatigue, greaterThan(peace.fatigue));
    expect(atWar.cash, lessThan(peace.cash));
    expect(atWar.strength, greaterThan(peace.strength));
    final recall = atWar.apply(StateOrder.standDown, 1901);
    expect(recall.defenseCost, peace.defenseCost);
    expect(recall.fatigue, 0);
    expect(recall.mobilized, false);
    const war = WorldPolitics(regions: {'GBR': RegionPolitics(warUntil: 1903)});
    final deployed = war.legislate('GBR', StateOrder.mobilize, 1900);
    expect(
      deployed
          .advance(1901, 1, initialCountries, managed: 'GBR')
          .of('GBR')
          .warUntil,
      1902,
    );
    expect(
      war.advance(1901, 1, initialCountries, managed: 'GBR').of('GBR').warUntil,
      1903,
    );
  });
  test(
    'Colonial payments are paired, shared, and cease after independence',
    () {
      final regions = initialCountries
          .where((c) => ['IND', 'GBR', 'BGD', 'PAK', 'MMR'].contains(c.id))
          .toList();
      final paid = world.advance(1901, 10, regions);
      expect(paid.governments.length, 2);
      expect(paid.government('GBR').report, contains('Transfer 2'));
      expect(paid.government('BGD').report, contains('Transfer -2'));
      final free = paid.enact('PAK', recognize: 1901);
      expect(free.government('BGD').regime, Regime.republic);
      expect(free.government('IND').nextSession(1901), 1905);
      expect(free.government('MMR').cash, paid.government('IND').cash);
      expect(
        free.advance(1902, 10, regions).government('GBR').report,
        contains('Transfer 0'),
      );
      final old = free.toJson()..remove('governments');
      expect(
        WorldPolitics.fromJson(old).government('BGD').regime,
        Regime.republic,
      );
    },
  );
  test(
    'A saved alternative world resumes deterministically across 100 years',
    () {
      var a = world;
      var b = world;
      for (var year = 1901; year <= 2000; year++) {
        a = a.advance(year, 73, initialCountries);
        if (year % 10 == 0) {
          b = WorldPolitics.fromJson(jsonDecode(jsonEncode(b.toJson())));
        }
        b = b.advance(year, 73, initialCountries);
      }
      expect(b.toJson(), a.toJson());
      expect(a.governments.length, foundations.length);
      for (final g in a.governments.values) {
        expect(g.strength, inInclusiveRange(0, 100));
        expect(g.output, inInclusiveRange(5, 100));
        expect(g.legitimacy, inInclusiveRange(0, 100));
      }
    },
  );
}
