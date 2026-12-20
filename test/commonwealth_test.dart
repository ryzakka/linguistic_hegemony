import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/founding.dart';
import 'package:linguistic_hegemony/features/simulation/data/campaign_save_storage.dart';
import 'package:linguistic_hegemony/features/simulation/data/initial_countries.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linguistic_hegemony/features/simulation/domain/regional_politics.dart';
import 'package:linguistic_hegemony/features/simulation/domain/country.dart';
import 'package:linguistic_hegemony/features/simulation/domain/language_family.dart';
import 'package:linguistic_hegemony/features/simulation/domain/game_state.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/game_controller.dart';

void main() {
  test('Promises can be honored or broken and survive a save', () {
    final c = Commonwealth.found();
    final vote = c.act(CouncilAction.support, c.proposers.first.id);
    final p = vote.dissenter!;
    final pledged = vote.act(CouncilAction.pledge, p);
    final state = Commonwealth.fromJson(
      jsonDecode(jsonEncode(pledged.toJson())),
    );
    expect(state.due, 1902);
    final good = state.advance(1902).act(CouncilAction.fulfill, p);
    final bad = state.advance(1903);
    expect(bad.cohesion, lessThan(good.cohesion));
    expect(bad.people[p].trust, lessThan(good.people[p].trust));
    expect(bad.due, isNull);
    expect(() => bad.act(CouncilAction.fulfill, p), throwsStateError);
    expect(() => good.act(CouncilAction.pledge, p), throwsStateError);
  });

  test('Regional tensions disrupt classes and resolve after peace', () {
    final hub = initialCountries.firstWhere((v) => v.id == 'IDN');
    const start = WorldPolitics(regions: {'IDN': RegionPolitics(tension: 95)});
    final conflict = start.advance(1901, 42, [hub]);
    final r = conflict.of('IDN');
    expect(r.reach(1901), lessThan(1));
    expect(conflict.events.first, contains('Konflik'));
    final loaded = WorldPolitics.fromJson(
      jsonDecode(jsonEncode(conflict.toJson())),
    );
    final peace = loaded.advance(r.warUntil, 42, [hub]);
    expect(peace.of('IDN').conflict(r.warUntil), false);
    expect(peace.events.first, contains('Perdamaian'));
    expect(peace.of('IDN').tension, 15);
  });

  test('Regional schools accelerate alternate independence timelines', () {
    final hub = initialCountries.firstWhere((v) => v.id == 'IDN');
    final schools = hub.copyWith(
      officialStatus: OfficialLanguageStatus.electiveCurriculum,
    );
    var first = const WorldPolitics(), second = const WorldPolitics();
    for (int y = 1901; y <= 2050; y++) {
      first = first.advance(y, 3, [hub]);
      second = second.advance(y, 3, [schools]);
    }
    expect(
      second.of('IDN').independentSince!,
      lessThan(first.of('IDN').independentSince!),
    );
    expect(second.events.where((e) => e.contains('merdeka')).length, 1);
  });

  testWidgets(
    'An active campaign starts at five and advances its cabinet with the calendar',
    (tester) async {
      final container = ProviderContainer();
      final ctrl = container.read(gameControllerProvider.notifier);
      GameState state() => container.read(gameControllerProvider);
      ctrl.prepareNewGroup(
        commonwealth: Commonwealth.found(),
        languageName: 'Lingua',
        family: LanguageFamily.austronesian,
        doctrine: LanguageDoctrine.tradePidgin,
        script: WritingScript.phonemicAlphabet,
        phonology: PhonologyStyle.analyticIsolating,
        difficulty: 'Santai',
      );
      final capital = state().culturalPoints;
      ctrl.selectOriginCountry('IDN');
      expect(state().isPaused, isTrue);
      ctrl.selectOriginCountry('IDN');
      expect(state().culturalPoints, capital + 4);
      expect(ctrl.sabotageAiResearch('IDN'), isFalse);
      await tester.pump(const Duration(seconds: 2));
      expect(state().currentDate, DateTime(1900));
      ctrl.setSpeed(1);
      final origin = state().countries.firstWhere((v) => v.id == 'IDN');
      expect(origin.fluentSpeakers, 5);
      expect(origin.passiveLearners, 120);
      final proponent = state().commonwealth!.proposers.first.id;
      expect(ctrl.councilAction(CouncilAction.support, proponent), true);
      expect(ctrl.councilAction(CouncilAction.support, proponent), false);
      final start = state().culturalPoints;
      expect(ctrl.councilAction(CouncilAction.mediate, 1), true);
      expect(state().culturalPoints, start - 2);
      await tester.pump(const Duration(seconds: 21));
      expect(state().commonwealth!.year, 1901);
      expect(state().world.regions.length, initialCountries.length);
      expect(
        state().countries.firstWhere((v) => v.id == 'IDN').totalSpeakers,
        greaterThan(125),
      );
      container.dispose();
    },
  );

  test('Cabinet seats are unique, bonuses depend on appointments', () {
    expect(() => Commonwealth.found(hires: [0, 1, 1, 3]), throwsArgumentError);
    final c = Commonwealth.found();
    final other = Commonwealth.found(hires: [0, 2, 1, 4]);
    expect(c.capital, greaterThan(other.capital));
    expect(c.tuitionBonus, greaterThan(other.tuitionBonus));
    expect(c.outreach, greaterThan(other.outreach));
  });
  test('Policies expire and leave a directed memory', () {
    final c = Commonwealth.found();
    final a = c.proposers.first, b = c.proposers.last;
    final decision = c.act(CouncilAction.support, a.id);
    expect(decision.program, a.study);
    expect(decision.people[b.id].affinity(a), lessThan(b.affinity(a)));
    expect(c.agendaOpen, true);
    expect(() => decision.act(CouncilAction.support, b.id), throwsStateError);
    expect(decision.advance(1904).program, a.study);
    final after = decision.advance(1905);
    expect(after.program, isNull);
    expect(after.archive, contains(contains('/5 suara')));
    expect(after.life.history.first, contains('tidak mencalonkan diri'));
  });
  test('Mediation and funding cannot be repeated indefinitely', () {
    final c = Commonwealth.found().act(CouncilAction.mediate, 1);
    expect(() => c.act(CouncilAction.mediate, 2), throwsStateError);
    final next = c.advance(1915);
    final child = next.people.firstWhere((p) => p.parent != null);
    final funded = next.act(CouncilAction.scholarship, child.id);
    expect(funded.people[child.id].mentor, isNotNull);
    expect(
      () => funded.act(CouncilAction.scholarship, child.id),
      throwsStateError,
    );
    expect(
      funded.advance(1955).people[child.id].memories.join(),
      contains('karya'),
    );
  });
  test('Lifetime charter and transfer on death', () {
    final c = Commonwealth.found(age: 70, charter: Charter.founder);
    var now = c;
    for (int y = 1901; y < 1930; y++) {
      now = now.advance(y);
      expect(now.leader.id == 0, now.people.first.alive);
    }
    expect(now.people.first.alive, false);
    expect(now.lifetime, false);
  });
  test(
    '150 years of succession keep five living directors and stable links',
    () {
      for (int seed = 0; seed < 15; seed++) {
        var c = Commonwealth.found(seed: seed, age: 22 + seed * 3);
        for (int i = 1; i <= 150; i++) {
          if (c.agendaOpen) {
            c = c.act(CouncilAction.support, c.proposers.first.id);
          }
          c = c.advance(1900 + i);
          expect(c.board.toSet(), hasLength(5));
          expect(
            c.delegates.every((p) => p.alive && p.age(c.year) >= 23),
            isTrue,
          );
          for (final p in c.people.where((p) => p.partner != null)) {
            if (c.people[p.partner!].partner != p.id) {
              fail('Pasangan tidak konsisten');
            }
          }
        }
        expect(c.generations, greaterThan(4));
        expect(c.people.take(5).every((p) => !p.alive), true);
      }
    },
  );
  test('Legacy saves and a loaded archive continue on the same timeline', () {
    final c = Commonwealth.found(
      seed: 7,
    ).act(CouncilAction.support, 2).advance(1942);
    final payload = <String, dynamic>{'currentDate': '1942-01-01'};
    final old = CampaignSaveStorage.reconstructGameState(
      payload,
      initialCountries,
    );
    expect(old.commonwealth!.year, 1942);
    payload['commonwealth'] = jsonDecode(jsonEncode(c.toJson()));
    final restored = CampaignSaveStorage.reconstructGameState(
      payload,
      initialCountries,
    );
    expect(
      restored.commonwealth!.advance(1990).toJson(),
      c.advance(1990).toJson(),
    );
  });
  test('Autonomy gates, failed and successful vote, annual budget', () {
    var c = Commonwealth.found();
    expect(
      () => c.act(CouncilAction.petition, 0, fluency: 1),
      throwsStateError,
    );
    for (int y = 1901; y <= 1940; y++) {
      c = c.advance(y);
      c = c.act(CouncilAction.mediate, c.board[1]);
    }
    expect(
      () => c.act(
        CouncilAction.petition,
        c.leader.id,
        fluency: .98,
        crisis: true,
      ),
      throwsStateError,
    );
    c = c.act(CouncilAction.petition, c.leader.id, fluency: .6);
    expect(
      () => c.act(CouncilAction.referendum, c.leader.id, fluency: 1),
      throwsStateError,
    );
    c = c.advance(1945);
    c = c.act(CouncilAction.referendum, c.leader.id, fluency: 0);
    expect(c.stage, CivicStage.autonomy);
    expect(
      () => c.act(CouncilAction.referendum, c.leader.id, fluency: 1),
      throwsStateError,
    );
    c = c.advance(1950);
    c = c.act(CouncilAction.referendum, c.leader.id, fluency: .9);
    expect(c.stage, CivicStage.republic);
    c = c.act(CouncilAction.budget, c.leader.id);
    expect(() => c.act(CouncilAction.budget, c.leader.id), throwsStateError);
  });
  testWidgets('Small-screen prologue offers a complete quick charter', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(640, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: FoundingScreen()));
    await tester.tap(find.text('Isi cepat'));
    await tester.pumpAndSettle();
    expect(find.text('Lingkaran Lima lengkap'), findsNothing);
    expect(find.text('Tandatangani piagam'), findsOneWidget);
    expect(find.byType(Portrait), findsNWidgets(5));
    expect(tester.takeException(), isNull);
  });
}
