import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/domain/institutions.dart';

final britain = Constituency(government: Government.start('GBR'));
final america = Constituency(government: Government.start('USA'));
Commonwealth reload(Commonwealth c) =>
    Commonwealth.fromJson(jsonDecode(jsonEncode(c.toJson())));

Commonwealth premier({int seats = 60}) {
  final json = Commonwealth.found().toJson();
  final life = json['life'];
  life['office'] = 'premier';
  life['seats'] = seats;
  life['reputation'] = 66;
  life['head'] = 0;
  return Commonwealth.fromJson(json);
}

void main() {
  test(
    'Founding a party needs an ally, respects budgets and uses the existing seats',
    () {
      final start = Commonwealth.found();
      expect(start.blocked(Move.foundParty, britain), isNotNull);
      final member = start.pursue(Move.pact, britain, target: 1);
      final founded = reload(member.pursue(Move.foundParty, britain));
      expect(founded.chairsParty, true);
      expect(founded.party.congress, 1904);
      expect(founded.life.seats, 0);
      expect(founded.life.actions, 0);
      expect(founded.life.money, start.life.money - 180);
      expect(founded.campaignEffect, 4);
      expect(founded.blocked(Move.foundParty, britain), isNotNull);
      expect(member.party.founded, false);
      expect(start.blocked(Move.reply, britain), isNotNull);
    },
  );

  test('A pre-intrigue save follows the existing chair only on migration', () {
    final before = Commonwealth.found(
      movement: Movement.party,
      joinExisting: true,
    );
    final j = before.toJson();
    j['life'].remove('party');
    final restored = Commonwealth.fromJson(j);
    expect(restored.party.chair, 1);
    expect(restored.party.congress, 1904);
    expect(reload(restored).toJson(), restored.toJson());
  });

  test(
    'A fragile ally betrays a challenger, a loyal ally can replace the party chair',
    () {
      final start = Commonwealth.found(
        movement: Movement.party,
        joinExisting: true,
      );
      final deal = start.pursue(Move.pact, britain, target: 2);
      expect(deal.allyWillDefect, true);
      final failed = reload(deal.pursue(Move.conspire, britain));
      expect(failed.life.ally, isNull);
      expect(failed.party.chair, 1);
      expect(failed.life.history.join(), contains('mengkhianati'));
      expect(failed.scandal, true);
      expect(failed.life.reputation, deal.life.reputation - 10);
      final recovered = failed
          .advance(1901, district: britain)
          .pursue(Move.reply, britain);
      expect(recovered.scandal, false);
      expect(recovered.blocked(Move.reply, britain), isNotNull);
      final loyal = deal
          .pursue(Move.meet, britain, target: 2)
          .advance(1901, district: britain);
      expect(loyal.allyWillDefect, false);
      final win = loyal.pursue(Move.conspire, britain);
      expect(
        win.party.lastCongress,
        contains('${loyal.extraordinaryVotes} dari 100'),
      );
      expect(win.chairsParty, true);
      expect(win.party.congress, 1905);
      expect(win.leader.id, 1);
      expect(win.player.id, 0);
      expect(win.life.office, Office.citizen);
    },
  );

  test(
    'A warned conspiracy can be stopped by either participant or disclosure',
    () {
      final warned = premier().advance(1901, district: britain);
      final p = warned.party;
      expect(p.deadline, 1902);
      expect(warned.plotBlocked, false);
      expect(warned.archive.join(), isNot(contains('bertemu diam-diam')));
      expect(warned.life.history.first, contains('bertemu diam-diam'));
      final broker = p.broker!.index;
      for (final c in [
        warned.pursue(Move.meet, britain, target: p.insider),
        warned.pursue(Move.visitBloc, britain, target: broker),
        warned
            .pursue(Move.investigate, britain, target: broker)
            .pursue(Move.disclose, britain, target: broker),
      ]) {
        expect(c.plotBlocked, true);
        final next = reload(c).advance(1902, district: britain);
        expect(next.party.plotting, false);
        expect(next.scandal, false);
        expect(next.life.executive, true);
        expect(next.party.lastMotion, isNull);
      }
    },
  );

  test(
    'An ignored plot topples the cabinet and the same character can return via parliament',
    () {
      final warned = premier().advance(1901, district: britain);
      final fallen = reload(warned).advance(1902, district: britain);
      expect(fallen.party.lastMotion, contains('55 suara'));
      expect(fallen.life.seats, 45);
      expect(fallen.life.office, Office.opposition);
      expect(fallen.scandal, true);
      expect(fallen.ruler!.id, isNot(0));
      expect(fallen.blocked(Move.noConfidence, america), isNotNull);
      expect(fallen.confidence(britain).yes, 45);
      final lost = fallen.pursue(Move.noConfidence, britain);
      expect(lost.life.executive, false);
      expect(lost.life.reputation, fallen.life.reputation - 5);
      final ally = fallen
          .pursue(Move.visitBloc, britain, target: 0)
          .pursue(Move.contract, britain, target: 0)
          .advance(1903, district: britain);
      final votes = ally.pursue(ally.life.network.demand!, britain);
      expect(votes.confidence(britain).passed, true);
      final restored = votes.pursue(Move.noConfidence, britain);
      expect(restored.ruler!.id, 0);
      expect(restored.player.id, warned.player.id);
      expect(restored.life.office, Office.premier);
      expect(restored.life.seats, 45);
      expect(restored.advance(1904, district: britain).life.executive, true);
      expect(restored.advance(1905, district: britain).scandal, false);
    },
  );

  test('Automatic congress and succession remain deterministic', () {
    final c = Commonwealth.found(movement: Movement.party, age: 56);
    final next = c.advance(1904, district: britain);
    expect(next.party.lastCongress, contains('1904'));
    expect(next.party.congress, 1908);
    final warned = c.advance(1901, district: britain);
    final successor = warned.successors.first;
    final switched = warned
        .pursue(Move.heir, britain, target: successor.id)
        .pursue(Move.retire, britain);
    expect(switched.player.id, successor.id);
    expect(switched.party.plotting, false);
    expect(switched.chairsParty, false);
    expect(switched.party.congress, 1902);
    expect(
      reload(switched).advance(1930, district: britain).toJson(),
      switched.advance(1930, district: britain).toJson(),
    );
  });
  test('A deceased chair cannot run in the replacement congress', () {
    for (final join in [true, false]) {
      var c = Commonwealth.found(movement: Movement.party, joinExisting: join);
      for (var y = 1901; y <= 1990; y++) {
        c = c.advance(y, district: america);
        expect(c.people[c.party.chair!].alive, isTrue, reason: 'chair in $y');
        expect(c.party.congress, greaterThan(y));
        expect(c.player.alive, isTrue);
        if (y % 5 == 0) c = reload(c);
      }
    }
  });
}
