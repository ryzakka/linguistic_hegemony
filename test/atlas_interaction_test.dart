import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguistic_hegemony/features/simulation/presentation/atlas_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'The font manifest includes CanvasKit default and atlas fallbacks',
    () async {
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final family in ['Roboto', ...atlasFallbacks]) {
        final entry = manifest.singleWhere((e) => e['family'] == family);
        final path = entry['fonts'].first['asset'] as String;
        expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
      }
    },
  );

  testWidgets('Only actionable frames handle taps including their markers', (
    t,
  ) async {
    var taps = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: atlasTheme,
        home: Scaffold(
          body: Column(
            children: [
              const Frame(child: Text('Laporan')),
              Frame(
                onTap: () => taps++,
                child: const Row(
                  children: [
                    Expanded(child: Text('Ajukan delegasi')),
                    ActionMark(label: 'Tinjau'),
                  ],
                ),
              ),
              const OrderButton('Putuskan', Icons.draw, null),
            ],
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(Frame).first,
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    await t.tap(find.text('Laporan'));
    await t.tap(find.text('Putuskan'));
    expect(taps, 0);
    await t.tap(find.text('Tinjau'));
    await t.tap(find.text('Ajukan delegasi'));
    expect(taps, 2);
  });

  testWidgets('All eight political tabs stay reachable on a narrow phone', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 640);
    addTearDown(t.view.reset);
    int? tapped;
    await t.pumpWidget(
      MaterialApp(
        theme: atlasTheme,
        home: Scaffold(
          body: AtlasTabs(
            items: List.generate(8, (i) => (Icons.groups, 'Menu $i')),
            selected: 0,
            onSelect: (i) => tapped = i,
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      final button = find.ancestor(
        of: find.text('Menu $i'),
        matching: find.byType(InkWell),
      );
      final size = t.getSize(button);
      expect(size.shortestSide, greaterThanOrEqualTo(48));
      await t.tap(button);
      expect(tapped, i);
    }
  });
}
