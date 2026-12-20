import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linguistic_hegemony/features/simulation/domain/game_state.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/atlas_ui.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/game_controller.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/country_detail_sheet.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/guide_encyclopedia_screen.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/language_leaderboard_dialog.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/political_council_dialog.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/game_end_dialog.dart';
import 'package:linguistic_hegemony/features/tech_tree/presentation/tech_tree_controller.dart';
import 'package:linguistic_hegemony/features/tech_tree/presentation/tech_tree_screen.dart';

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

  for (final size in [
    const Size(1280, 720),
    const Size(960, 600),
    const Size(640, 320),
    const Size(375, 720),
  ]) {
    void resize(WidgetTester tester) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('Research controls, dependencies and refunds $size', (
      tester,
    ) async {
      resize(tester);
      final box = ProviderContainer();
      try {
        final ctrl = box.read(gameControllerProvider.notifier);
        ctrl.selectOriginCountry('IDN');
        ctrl.setPaused(true);
        final before = box.read(gameControllerProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: box,
            child: MaterialApp(theme: atlasTheme, home: const TechTreeScreen()),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> pick(Finder f) async {
          if (f.hitTestable().evaluate().isEmpty) {
            await tester.ensureVisible(f);
          }
          await tester.pumpAndSettle();
          await tester.tap(f);
          await tester.pumpAndSettle();
        }

        for (final label in [
          'Linguistik',
          'Institusi',
          'Diplomasi',
          'Jaringan & media',
        ]) {
          await pick(find.text(label).first);
        }
        final rail = find.byKey(const ValueKey('vec_rail_telegraph'));
        await pick(find.byKey(const ValueKey('vec_maritime_shipping')));
        expect(find.textContaining('Terkunci  ·'), findsOneWidget);
        if (size.width < 540) await pick(find.byTooltip('Kembali ke cabang'));
        await pick(rail);
        final preview = GameController.withTechnology(
          before,
          box
              .read(techTreeProvider)
              .firstWhere((n) => n.id == 'vec_rail_telegraph'),
        );
        await pick(find.textContaining('Sahkan   ·'));
        expect(
          box.read(gameControllerProvider).globalCommercial,
          preview.globalCommercial,
        );
        expect(
          box.read(gameControllerProvider).culturalPoints,
          before.culturalPoints - 8,
        );
        if (size.width >= 960) {
          await pick(find.byKey(const ValueKey('vec_maritime_shipping')));
          expect(find.textContaining('Terkunci  ·'), findsNothing);
          await pick(
            find.descendant(
              of: find.bySubtype<TextButton>(),
              matching: find.text('Jalur kereta'),
            ),
          );
        }
        await pick(find.textContaining('Cabut   +4 CIP'));
        final result = box.read(gameControllerProvider);
        expect(result.globalCommercial, before.globalCommercial);
        expect(result.culturalPoints, before.culturalPoints - 4);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        box.dispose();
      }
    });
    testWidgets('Reports, archives and campaign ending $size', (tester) async {
      resize(tester);
      final box = ProviderContainer();
      try {
        final ctrl = box.read(gameControllerProvider.notifier);
        ctrl.selectOriginCountry('IDN');
        ctrl.setPaused(true);
        final game = box.read(gameControllerProvider);
        Future<void> show(Widget child) async {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: box,
              child: MaterialApp(
                theme: atlasTheme,
                home: Scaffold(body: child),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        Future<void> tap(String name) async {
          final label = find.textContaining(name).first;
          await tester.ensureVisible(label);
          await tester.pumpAndSettle();
          await tester.tap(label);
          await tester.pumpAndSettle();
        }

        await show(const CountryDashboardDialog(countryId: 'IDN'));
        if (size.width < 760) await tap('Data');
        for (final tab in ['Dinamika', 'Struktur', 'Sejarah', 'Lawan']) {
          await tap(tab);
        }
        if (size.width < 760) await tap('Diplomasi & Aksi');
        await show(LanguageLeaderboardDialog(gameState: game));
        if (size.width < 760) await tap('Grafik');
        await show(const PoliticalCouncilDialog());
        if (size.width < 760) await tap('Kursi P5');
        await tap('Kaukus');
        await tap('Landmark');
        await show(const GuideEncyclopediaScreen());
        await tap('Ensiklopedia');
        await tester.enterText(find.byType(TextField), 'Piagam PBB');
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(ExpansionTile, 'Piagam PBB'),
          findsOneWidget,
        );
        await tap('Tentang');
        await show(
          GameEndDialog(
            state: game.copyWith(status: GameStatus.victory),
            onRestart: () {},
          ),
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        box.dispose();
      }
    });
  }
}
