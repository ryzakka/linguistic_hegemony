// Run with dart run tool/political_sweep.dart. Keep rosters identical between
// strategies. This isolates politics from evolving world events and research.
import 'dart:io';
import 'dart:math';
import 'package:linguistic_hegemony/features/simulation/domain/commonwealth.dart';
import 'package:linguistic_hegemony/features/simulation/domain/institutions.dart';

enum Strategy { ignore, meet, visit, respond, adapt }

void main() {
  const profiles = ['USA', 'GBR', 'FRA', 'RUS', 'DEU', 'IDN', 'CAN', 'JPN'];
  for (final strategy in Strategy.values) {
    var plots = 0, stopped = 0, scandals = 0, cases = 0, mandates = 0;
    var actions = 0, coins = 0;
    final motives = <Motive, int>{};
    for (final id in profiles) {
      final district = Constituency(government: Government.start(id));
      for (final join in [true, false]) {
        for (var seed = 1900; seed < 1910; seed++) {
          final hires = List.generate(candidates.length, (i) => i)
            ..shuffle(Random(seed));
          var c = Commonwealth.found(
            movement: Movement.party,
            joinExisting: join,
            seed: seed,
            hires: hires.take(4).toList(),
          );
          cases++;
          var heldOffice = false;
          void act(Move m, {int? target}) {
            if (c.blocked(m, district, target: target) == null) {
              c = c.pursue(m, district, target: target);
            }
          }

          for (int year = 1900; year < 1920; year++) {
            if (c.party.plotting) {
              plots++;
              final before = c.life;
              final p = c.party;
              motives.update(p.motive, (n) => n + 1, ifAbsent: () => 1);
              final move = switch (strategy) {
                Strategy.ignore => null,
                Strategy.meet => Move.meet,
                Strategy.visit => Move.visitBloc,
                Strategy.respond || Strategy.adapt => c.counterMove,
              };
              if (move != null) {
                act(
                  move,
                  target: switch (move) {
                    Move.meet => p.insider,
                    Move.visitBloc => p.broker!.index,
                    _ => null,
                  },
                );
              }
              if (strategy == Strategy.adapt && !c.plotBlocked) {
                final b = p.broker!;
                if (c.life.network.trust(b) >= 45) {
                  act(Move.visitBloc, target: b.index);
                } else {
                  act(Move.investigate, target: b.index);
                  act(Move.disclose, target: b.index);
                }
              }
              actions += before.actions - c.life.actions;
              coins += before.money - c.life.money;
              if (c.plotBlocked) stopped++;
            }
            act(Move.run);
            act(Move.organize);
            final prior = c.scandal;
            c = c.advance(year + 1, district: district);
            if (c.scandal && !prior) scandals++;
            heldOffice |= c.life.executive;
          }
          if (heldOffice) mandates++;
        }
      }
    }
    stdout.writeln(
      '${strategy.name}: $cases campaigns, $stopped/$plots blocked immediately, $scandals scandals, $mandates executives. $actions actions, $coins coins. $motives',
    );
  }
}
