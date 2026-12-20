import 'atlas_ui.dart';
import 'founding.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../domain/game_state.dart';

class GameEndDialog extends StatelessWidget {
  final GameState state;
  final VoidCallback onRestart;

  const GameEndDialog({
    super.key,
    required this.state,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final isVictory = state.status == GameStatus.victory;
    final dateFormat = DateFormat('dd MMMM yyyy');
    final numberFormat = NumberFormat('#,###');
    final fluencyPct = (state.globalHegemonyProgress * 100).toStringAsFixed(1);
    final exposurePct = (state.globalExposureProgress * 100).toStringAsFixed(1);
    final epitaph = state.evaluateLeadershipEpitaph();
    final council = state.commonwealth;
    return Scene(
      hall: isVictory,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Frame(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Inlay(
                    caption(
                      isVictory ? 'Warisan bahasa dunia' : 'Akhir perjalanan',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        if (council != null)
                          Center(
                            child: Portrait(
                              council.leader,
                              council.year,
                              size: 88,
                            ),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          epitaph.$1,
                          textAlign: TextAlign.center,
                          style: display(24, isVictory ? brass : coral),
                        ),
                        if (council != null)
                          Text(
                            '${council.title}    ·    ${council.generations} generasi    ·    ${council.leader.name}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: brass),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          epitaph.$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, color: ivory),
                        ),
                        const Divider(height: 30, color: rim),
                        Wrap(
                          spacing: 20,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceEvenly,
                          children: [
                            for (final (title, value) in [
                              ('Tanggal', dateFormat.format(state.currentDate)),
                              (
                                'Semua penutur',
                                '${numberFormat.format(state.totalSpeakers)} ($exposurePct%)',
                              ),
                              ('Fasih dan asli', '$fluencyPct%'),
                              (
                                'Sekutu PBB',
                                '${state.councilAllyVotes} negara',
                              ),
                            ])
                              Column(
                                children: [
                                  caption(title),
                                  Text(
                                    value,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const Divider(height: 30, color: rim),
                        caption('Kronik ${state.languageName}'),
                        for (final text in state.chronicleLog.reversed)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              text,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 15,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  OrderButton(
                    'Kembali ke menu',
                    Icons.home_outlined,
                    onRestart,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
