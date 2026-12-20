import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/domain/language_family.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/commonwealth_screen.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/game_controller.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/game_setup_screen.dart';

void main() {
  for (final size in [
    const Size(640, 320),
    const Size(375, 720),
    const Size(1280, 720),
  ]) {
    testWidgets('Menu to language studio $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: GameSetupScreen())),
      );
      await tester.pumpAndSettle();
      for (final title in [
        'Mulai kampanye',
        'Ciptakan pendiri',
        'Isi cepat',
        'Tandatangani piagam',
        'Atur doktrin',
      ]) {
        final button = find.text(title);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: title);
      }
      expect(find.text('Jalan penyebaran'), findsOneWidget);
      expect(find.text('Buka peta dunia'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });
  }
  testWidgets('Vote preview leaves trust unchanged until the player decides', (
    tester,
  ) async {
    final container = ProviderContainer();

    final ctrl = container.read(gameControllerProvider.notifier);
    ctrl.prepareNewGroup(
      commonwealth: Commonwealth.found(),
      languageName: 'Lingua',
      family: LanguageFamily.austronesian,
      doctrine: LanguageDoctrine.tradePidgin,
      script: WritingScript.phonemicAlphabet,
      phonology: PhonologyStyle.analyticIsolating,
      difficulty: 'Normal',
    );
    ctrl.selectOriginCountry('IDN');
    ctrl.setPaused(true);
    Commonwealth read() => container.read(gameControllerProvider).commonwealth!;
    final initial = read();
    final preview = initial.act(
      CouncilAction.support,
      initial.proposers.first.id,
    );
    final opponent = initial.people[preview.dissenter!];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CommonwealthScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        '${opponent.trust}% → ${preview.people[opponent.id].trust}%',
      ),
      findsWidgets,
    );
    expect(read().agendaOpen, isTrue);
    expect(read().people[opponent.id].trust, opponent.trust);
    final button = find.text('Dukung usul').first;
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(read().people[opponent.id].trust, preview.people[opponent.id].trust);
    expect(read().cohesion, preview.cohesion);
    expect(find.text('Agenda berjalan'), findsOneWidget);
    await tester.tap(find.text('Pengurus'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('suara').evaluate().length,
      greaterThanOrEqualTo(5),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
}
