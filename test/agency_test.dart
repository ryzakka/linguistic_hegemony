import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/simulation/data/initial_countries.dart';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/domain/institutions.dart';
import 'package:linguistic_hegemony/features/simulation/domain/regional_politics.dart';

final uk = Constituency(government: Government.start('GBR'));
Commonwealth reload(Commonwealth c) =>
    Commonwealth.fromJson(jsonDecode(jsonEncode(c.toJson())));

Commonwealth plot(Motive motive) {
  final start = Commonwealth.found(
    movement: Movement.party,
    age: 56,
  ).advance(1901, district: uk);
  final j = start.toJson();
  j['life']['party']['motive'] = motive.name;
  return Commonwealth.fromJson(j);
}

void main() {
  test('An unplayed board builds bases, directed ties and a public record', () {
    final c = Commonwealth.found();
    final next = c.advance(1902, district: uk);
    final organizer = next.partners.singleWhere((p) => p.following > 0);
    expect(next.life.lastInitiative, contains(organizer.name));
    expect(
      next.partners.where((p) => p.ties.isNotEmpty).length,
      greaterThanOrEqualTo(2),
    );
    expect(next.backing(organizer), organizer.score(next.year) + 4);
    expect(c.people[organizer.id].following, 0);
    expect(
      reload(next).advance(1920, district: uk).toJson(),
      next.advance(1920, district: uk).toJson(),
    );
  });
  test('Motives depend on past treatment, ambition and personal values', () {
    final c = Commonwealth.found(hires: [0, 5, 1, 2]);
    expect(c.motiveOf(c.people[1]), Motive.principle);
    expect(c.motiveOf(c.people[2]), Motive.funds);
    expect(c.motiveOf(c.people[3].update(following: 1)), Motive.leadership);
    expect(c.motiveOf(c.people[2].update(ties: {0: -10})), Motive.grievance);
    expect(c.motiveOf(c.people[2].update(ties: {0: -18})), Motive.refusal);
  });
  test(
    'Each demand survives saving, costs an action and cannot be redeemed twice',
    () {
      for (final m in [
        Motive.principle,
        Motive.funds,
        Motive.leadership,
        Motive.grievance,
      ]) {
        final c = reload(plot(m));
        final id = c.party.insider!;
        final met = c.pursue(Move.meet, uk, target: id);
        expect(met.plotBlocked, false);
        final move = c.counterMove!;
        final a = reload(met.pursue(move, uk));
        expect(a.party.settled, true);
        expect(a.plotBlocked, true);
        expect(a.life.actions, 0);
        expect(a.life.money, met.life.money - move.cost);
        expect(a.blocked(move, uk), isNotNull);
        if (m == Motive.leadership) {
          expect(a.endorsementPenalty, 10);
          expect(a.challenger.id, id);
          expect(a.advance(1904, district: uk).endorsementPenalty, 0);
        }
        if (m == Motive.grievance) {
          expect(a.life.reputation, met.life.reputation - 6);
        }
        if (move.confidential) expect(a.archive, met.archive);
        expect(a.advance(1902, district: uk).scandal, isFalse);
      }
    },
  );
  test(
    'A hardliner refuses a personal approach but can lose faction support',
    () {
      final c = plot(Motive.refusal);
      expect(c.counterMove, isNull);
      expect(c.blocked(Move.grant, uk), isNotNull);
      final met = c.pursue(Move.meet, uk, target: c.party.insider);
      expect(met.plotBlocked, false);
      final safe = met.pursue(
        Move.visitBloc,
        uk,
        target: c.party.broker!.index,
      );
      expect(safe.plotBlocked, true);
      expect(safe.advance(1902, district: uk).scandal, false);
    },
  );
  test('Old plots retain their original loyalty terms without new fields', () {
    final j = plot(Motive.funds).toJson();
    for (final key in ['initiative', 'suspended', 'estates', 'deferMarriage']) {
      j['life'].remove(key);
    }
    for (final key in ['motive', 'settled', 'endorsed']) {
      j['life']['party'].remove(key);
    }
    for (final p in j['people']) {
      p.remove('following');
    }
    final c = Commonwealth.fromJson(j);
    expect(c.life.estates, isEmpty);
    expect(c.counterMove, Move.meet);
    expect(c.pursue(Move.meet, uk, target: c.party.insider).plotBlocked, true);
  });
  test(
    'Retirement transmits family scandal, relationships and unspent actions',
    () {
      final c = plot(Motive.funds);
      final heir = c.successors.first.id;
      final friend = c.partners.firstWhere((p) => p.id != heir).id;
      final start = c
          .pursue(Move.meet, uk, target: friend)
          .pursue(Move.heir, uk, target: heir);
      final next = reload(start.pursue(Move.retire, uk));
      expect(next.player.id, heir);
      expect(next.scandal, true);
      expect(next.life.actions, 1);
      expect(
        next.people[friend].ties[heir],
        (start.people[friend].ties[heir] ?? 0) + 6,
      );
      expect(next.pursue(Move.reply, uk).scandal, false);
    },
  );
  test(
    'Marriage proposals have stable identities, opposing impacts and two-way links',
    () {
      final start = Commonwealth.found().pursue(Move.deferMarriage, uk);
      expect(start.life.actions, 2);
      final c = reload(start).advance(1910, district: uk);
      expect(c.spouse, isNull);
      for (final m in [Move.marryLabor, Move.marryTrade]) {
        final a = reload(c.pursue(m, uk));
        expect(a.spouse!.name, c.proposal(m).name);
        expect(a.spouse!.partner, a.life.actor);
        expect(a.spouse!.age(a.year), greaterThanOrEqualTo(18));
        expect(
          a.life.network.trust(Bloc.industry),
          m == Move.marryTrade ? 60 : 35,
        );
        expect(
          a.life.network.trust(Bloc.union),
          m == Move.marryTrade ? 35 : 60,
        );
        expect(a.blocked(m, uk), isNotNull);
        final backed = a
            .pursue(a.spouse!.constituency.campaign, uk)
            .advance(1911, district: uk);
        expect(backed.spouse!.ties[a.life.actor], 18);
      }
    },
  );
  test(
    'Assets respond to treaties, research and crisis, and pass to an heir',
    () {
      final c = Commonwealth.found(
        age: 56,
      ).pursue(Move.enterprise, uk).pursue(Move.print, uk);
      expect(c.estateIncome(uk), 18);
      expect(
        c.estateIncome(
          const Constituency(rail: true, radio: true, treaties: 3),
        ),
        32,
      );
      const crisis = Constituency(crisis: true);
      final closed = reload(c).advance(1901, district: crisis);
      expect(closed.estateIncome(crisis), 0);
      expect(closed.life.money, c.life.money + c.life.income);
      final active = reload(closed).advance(1902, district: uk);
      expect(active.archive.join(), contains('beroperasi kembali'));
      final heir = active.successors.first.id;
      final next = active
          .pursue(Move.heir, uk, target: heir)
          .pursue(Move.retire, uk);
      expect(next.life.estates, c.life.estates);
      expect(next.life.office, Office.citizen);
    },
  );
  test('Schools help the home colony only in peacetime', () {
    const d = Constituency(dependent: true);
    final c = Commonwealth.found(
      movement: Movement.independence,
    ).pursue(Move.teach, d);
    expect(c.supportsAutonomy(d), true);
    expect(
      c.supportsAutonomy(
        const Constituency(dependent: true, restrictedSchools: true),
      ),
      false,
    );
    expect(c.supportsAutonomy(uk), false);
    const world = WorldPolitics.january1900;
    final countries = initialCountries
        .where((c) => ['IDN', 'ACE', 'PHL'].contains(c.id))
        .toList();
    final base = world.advance(1901, 7, countries);
    final change = world.advance(
      1901,
      7,
      countries,
      home: 'IDN',
      schoolMovement: true,
    );
    expect(change.of('IDN').selfRule, base.of('IDN').selfRule + 1);
    expect(change.of('PHL').selfRule, base.of('PHL').selfRule);
    final war = world.advance(
      1901,
      7,
      countries,
      home: 'ACE',
      schoolMovement: true,
    );
    expect(war.of('ACE').selfRule, base.of('ACE').selfRule);
  });
}
