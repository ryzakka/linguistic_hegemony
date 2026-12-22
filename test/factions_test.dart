import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/simulation/data/initial_countries.dart';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/domain/institutions.dart';
import 'package:linguistic_hegemony/features/simulation/domain/regional_politics.dart';

const world = WorldPolitics.january1900;
Constituency district(String id) => Constituency(
  government: world.government(id),
  dependent: world.administered(id),
);
Commonwealth resume(Commonwealth c) =>
    Commonwealth.fromJson(jsonDecode(jsonEncode(c.toJson())));
Commonwealth deal(Bloc b, Constituency d, {Commonwealth? start}) =>
    (start ?? Commonwealth.found())
        .pursue(Move.visitBloc, d, target: b.index)
        .pursue(Move.contract, d, target: b.index);
Commonwealth representative(int seats, {Office office = Office.deputy}) {
  final j = Commonwealth.found().toJson();
  final life = j['life'] as Map;
  life['seats'] = seats;
  life['office'] = office.name;
  life['reputation'] = 70;
  if (office == Office.president) life['head'] = 0;
  return Commonwealth.fromJson(j);
}

void main() {
  final uk = district('GBR');
  final usa = district('USA');
  final russia = district('RUS');
  test('Consultative division counts each seat once and cannot enact laws', () {
    final c = representative(33);
    final g = usa.government!;
    final vote = c.life.network.vote(c.life, g, c.year, Bloc.reform);
    expect(vote.yes, 33 + vote.seats[Bloc.reform]!);
    final passed = resume(
      c.pursue(Move.petition, usa, target: Bloc.reform.index),
    );
    expect(passed.life.network.lastVote, contains('${vote.yes} setuju'));
    expect(passed.life.laws, 0);
    expect(passed.life.reputation, c.life.reputation + (vote.passed ? 5 : -3));
    expect(
      passed.blocked(Move.petition, usa, target: Bloc.order.index),
      isNotNull,
    );
    expect(
      c.blocked(Move.petition, usa, target: Bloc.industry.index),
      isNotNull,
    );
    final citizen = Commonwealth.found();
    final defeat = citizen.pursue(
      Move.petition,
      usa,
      target: Bloc.people.index,
    );
    expect(defeat.life.network.lastVote, contains('ditolak'));
    final met = citizen.pursue(Move.visitBloc, usa, target: Bloc.order.index);
    final win = met.pursue(Move.petition, usa, target: Bloc.reform.index);
    expect(win.life.network.lastVote, contains('diterima'));
    expect(win.life.power(Power.press), met.life.power(Power.press) + 5);
  });

  test(
    'Cabinet appointments displace rivals and expire with the executive',
    () {
      final c = representative(62, office: Office.president);
      final g = usa.government!;
      const p = Portfolio.treasury;
      final old = c.life.network.minister(p, g);
      final next = p.other(old);
      expect(c.blocked(Move.appoint, usa, target: next.index), isNotNull);
      final met = c.pursue(Move.visitBloc, usa, target: next.index);
      final cabinet = resume(met.pursue(Move.appoint, usa, target: next.index));
      expect(cabinet.life.network.trust(old), 30);
      expect(cabinet.life.network.trust(next), 70);
      expect(cabinet.life.network.minister(p, g), next);
      expect(c.life.network.minister(p, g), old);
      final january = cabinet.advance(1901, district: usa);
      expect(january.life.power(p.power), cabinet.life.power(p.power) + 1);
      final retired = january.pursue(Move.resign, usa);
      expect(retired.life.network.minister(p, g), old);
      expect(retired.blocked(Move.appoint, usa, target: next.index), isNotNull);
    },
  );

  test('Files have exclusive outcomes, personal finances and succession', () {
    const b = Bloc.industry;
    final g = uk.government!;
    final leader = BlocLeader.at(b, g, 1900);
    final start = Commonwealth.found();
    expect(start.blocked(Move.disclose, uk, target: b.index), isNotNull);
    final known = resume(start.pursue(Move.investigate, uk, target: b.index));
    final protected = known.pursue(Move.protect, uk, target: b.index);
    final published = resume(known.pursue(Move.disclose, uk, target: b.index));
    expect(known.life.network.file(b), FileStatus.known);
    expect(protected.life.network.trust(b), 65);
    expect(published.life.network.file(b), FileStatus.public);
    expect(published.life.network.wealth(leader), leader.fortune ~/ 2);
    expect(published.life.network.trust(b), 5);
    expect(published.life.network.trust(Bloc.union), 50);
    expect(published.life.network.diary(b).first, contains('dibocorkan'));
    final attack = published.advance(1903, district: uk);
    expect(attack.life.network.wealth(leader), leader.fortune ~/ 2 - 60);
    expect(attack.life.network.diary(b).first, contains('kampanye'));
    expect(attack.blocked(Move.protect, uk, target: b.index), isNotNull);
    final newTerm = resume(attack).advance(leader.until + 1, district: uk);
    expect(newTerm.life.network.file(b), FileStatus.sealed);
    expect(newTerm.life.network.diary(b).join(), isNot(contains('dibocorkan')));
  });

  test(
    'Saves without cabinet or personal files keep their existing memory',
    () {
      final j = Commonwealth.found()
          .pursue(Move.visitBloc, uk, target: 0)
          .toJson();
      for (final k in [
        'diary',
        'wealth',
        'files',
        'appointments',
        'lastVote',
      ]) {
        j['life']['network'].remove(k);
      }
      final c = resume(Commonwealth.fromJson(j));
      expect(c.life.network.diary(Bloc.reform).single, contains('Pertemuan'));
      expect(c.life.network.file(Bloc.reform), FileStatus.sealed);
      expect(c.life.network.lastVote, isNull);
    },
  );
  test(
    'Independence dissolves a court agreement without punishing the player',
    () {
      final canada = district('CAN');
      final signed = deal(Bloc.court, canada);
      final free = world.enact('CAN', recognize: 1900).government('CAN');
      final citizen = signed.underCharter(free);
      expect(citizen.life.network.patron, isNull);
      expect(citizen.life.reputation, signed.life.reputation);
      expect(signed.life.network.patron, Bloc.court);
      expect(citizen.life.history.first, contains('dibatalkan'));
    },
  );
  test(
    'Leader changes break personal alignments but preserve the institution',
    () {
      final g = uk.government!;
      const b = Bloc.industry;
      final chief = BlocLeader.at(b, g, 1900);
      final first = chief.until + 1;
      final saved = Commonwealth.found()
          .advance(first - 1, district: uk)
          .toJson();
      saved['life']['network']['trust']['industry'] = 85;
      saved['life']['network']['until']['industry'] = first + 2;
      final c = Commonwealth.fromJson(saved).advance(first, district: uk);
      expect(BlocLeader.at(b, g, first).name, isNot(chief.name));
      expect(BlocLeader.at(b, g, chief.until).portraitSet, chief.portraitSet);
      expect(BlocLeader.at(b, g, first).portraitSet, isNot(chief.portraitSet));
      expect(c.life.network.aligned(b, first), false);
      expect(c.life.network.trust(b), 65);
      expect(c.life.network.memory(b), contains('mengambil alih'));
    },
  );
  test(
    'Parties divide the remaining chamber, estates never create extra votes',
    () {
      final network = Commonwealth.found().life.network;
      for (final id in foundations.keys) {
        final g = world.government(id);
        for (final owned in [0, 25, 44, 51, 99, 100]) {
          final votes = network.seats(g, owned);
          expect(votes.keys, orderedEquals(Bloc.parties));
          expect(votes.values.fold(owned, (sum, n) => sum + n), 100);
        }
        final leaders = Bloc.values
            .where((b) => b.present(g))
            .map((b) => BlocLeader.at(b, g, 1900));
        expect(
          leaders.map((l) => l.name).toSet().length,
          leaders.length,
          reason: id,
        );
      }
      expect(Bloc.court.present(usa.government!), false);
      expect(Bloc.court.present(russia.government!), true);
      expect(
        Bloc.nobility.influence(russia.government!),
        greaterThan(Bloc.nobility.influence(usa.government!)),
      );
      expect(
        Bloc.union.influence(usa.government!),
        greaterThan(Bloc.union.influence(russia.government!)),
      );
    },
  );
  test(
    'Faction orders validate independent IDs, treasury and action limits',
    () {
      final start = Commonwealth.found();
      expect(start.blocked(Move.contract, uk, target: 0), isNotNull);
      for (final id in [-1, 9, Bloc.court.index]) {
        expect(start.blocked(Move.visitBloc, usa, target: id), isNotNull);
      }
      final c = deal(Bloc.court, russia, start: start);
      expect(start.life.network.trust(Bloc.court), 45);
      expect(c.life.network.trust(Bloc.court), 60);
      expect(c.life.money, start.life.money - 65);
      expect(c.life.actions, 0);
      expect(c.life.network.patron, Bloc.court);
      expect(c.life.network.deadline, 1902);
      expect(c.blocked(Move.visitBloc, russia, target: 1), isNotNull);
      expect(
        c
            .advance(1901, district: russia)
            .blocked(Move.contract, russia, target: 1),
        isNotNull,
      );
    },
  );
  test(
    'Fulfilling a court promise improves approval and persists after save',
    () {
      final c = resume(
        deal(Bloc.court, russia),
      ).advance(1901, district: russia);
      final action = c.life.network.demand!;
      final next = resume(c.pursue(action, russia));
      expect(next.life.network.patron, isNull);
      expect(next.life.network.aligned(Bloc.court, next.year), true);
      expect(next.popularSupport(russia), greaterThan(0));
      expect(
        russia.palaceSupport(next.life, next.year),
        russia.palaceSupport(next.life) + 8,
      );
      expect(c.life.network.aligned(Bloc.court, c.year), false);
      expect(
        resume(next).advance(1912, district: russia).toJson(),
        next.advance(1912, district: russia).toJson(),
      );
    },
  );
  test('A promise lasts through the deadline and breach damages trust', () {
    final c = deal(Bloc.union, usa).advance(1902, district: usa);
    expect(c.life.network.patron, Bloc.union);
    final broken = resume(c).advance(1903, district: usa);
    expect(broken.life.network.patron, isNull);
    expect(broken.life.network.trust(Bloc.union), lessThan(30));
    expect(broken.life.reputation, c.life.reputation - 10);
    expect(broken.life.history.join(), contains('mengecam'));
    final fulfilled = c.pursue(c.life.network.demand!, usa);
    expect(fulfilled.life.network.aligned(Bloc.union, 1902), true);
  });
  test('A minority cabinet needs an actual party majority and can lose it', () {
    final member = representative(45);
    expect(member.blocked(Move.ministry, uk), isNotNull);
    var c = deal(Bloc.reform, uk, start: member).advance(1901, district: uk);
    c = c.pursue(c.life.network.demand!, uk);
    expect(c.partySeats(uk), greaterThan(5));
    expect(c.blocked(Move.ministry, usa), isNotNull);
    final cabinet = c.pursue(Move.ministry, uk);
    expect(cabinet.life.office, Office.premier);
    expect(cabinet.life.seats, 45);
    expect(cabinet.ruler!.id, cabinet.player.id);
    final j = cabinet.toJson();
    j['life']['network']['until']['reform'] = 1901;
    final fallen = Commonwealth.fromJson(j).advance(1902, district: uk);
    expect(fallen.life.office, Office.opposition);
    expect(fallen.player.id, cabinet.player.id);
  });
  test(
    'Labor law helps unions at the expense of industrialists and can complete an ambition',
    () {
      final cabinet = representative(60, office: Office.president);
      final c = deal(
        Bloc.union,
        usa,
        start: cabinet,
      ).advance(1901, district: usa);
      expect(c.life.network.demand, Move.labor);
      final law = c.pursue(Move.labor, usa);
      expect(law.life.network.trust(Bloc.union), greaterThan(60));
      expect(law.life.network.trust(Bloc.industry), lessThan(45));
      expect(law.life.network.trust(Bloc.people), greaterThan(45));
      final next = law.advance(1902, district: usa);
      expect(next.life.network.milestone(Bloc.union), 1902);
      expect(
        next.life.network.until(Bloc.union),
        lessThanOrEqualTo(
          BlocLeader.at(Bloc.union, usa.government!, 1902).until,
        ),
      );
    },
  );
  test(
    'An invitation waives the trust threshold and expires after one year',
    () {
      final c = Commonwealth.found().advance(1902, district: russia);
      final b = c.life.network.invitation!;
      expect(resume(c).blocked(Move.contract, russia, target: b.index), isNull);
      expect(c.advance(1903, district: russia).life.network.invitation, isNull);
      expect(
        c
            .pursue(Move.contract, russia, target: b.index)
            .life
            .network
            .invitation,
        isNull,
      );
    },
  );
  test(
    'Unrest affects real production and military support eases emergency motions',
    () {
      final c = deal(Bloc.officers, uk).advance(1901, district: uk);
      final backed = c.pursue(Move.military, uk);
      expect(uk.coup(backed.life, 1901), uk.coup(c.life, 1901) - 8);
      final j = Commonwealth.found().toJson();
      j['life']['network']['trust']['union'] = 10;
      final hostile = Commonwealth.fromJson(j).life.network;
      final country = initialCountries.where((c) => c.id == 'USA').toList();
      for (final year in [1901, 1902, 1903]) {
        if (DomesticPressure.resolve(
              usa.government!,
              year,
              0,
              contacts: hostile,
            ) ==
            null) {
          continue;
        }
        final base = world.advance(year, 1, country, managed: 'USA');
        final strike = world.advance(
          year,
          1,
          country,
          managed: 'USA',
          home: 'USA',
          contacts: hostile,
        );
        expect(
          strike.government('USA').output,
          base.government('USA').output - 5,
        );
        expect(strike.events.first, contains('mogok'));
        return;
      }
      fail('No strike in a full cycle');
    },
  );
  test(
    'An heir keeps the outstanding demand and old saves start with neutral contacts',
    () {
      final save = Commonwealth.found().toJson();
      save['life'].remove('network');
      expect(Commonwealth.fromJson(save).life.network.trust(Bloc.clergy), 45);
      final c = Commonwealth.found(age: 56);
      final signed = deal(Bloc.clergy, uk, start: c);
      final heir = signed.successors.first;
      final next = signed
          .pursue(Move.heir, uk, target: heir.id)
          .pursue(Move.retire, uk);
      expect(next.life.network.patron, Bloc.clergy);
      expect(
        next.life.network.diary(Bloc.clergy).join(),
        contains('Pertemuan'),
      );
      final inherited = resume(next).advance(1901, district: uk);
      final kept = inherited.pursue(inherited.life.network.demand!, uk);
      expect(kept.life.network.patron, isNull);
      expect(kept.life.network.aligned(Bloc.clergy, 1901), true);
      expect(
        next.advance(1903, district: uk).life.network.trust(Bloc.clergy),
        lessThan(45),
      );
      expect(next.life.network.trust(Bloc.clergy), 52);
      expect(next.life.actor, heir.id);
    },
  );
}
