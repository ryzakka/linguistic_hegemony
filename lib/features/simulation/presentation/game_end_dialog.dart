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
    final exposurePct =
    (state.globalExposureProgress * 100).toStringAsFixed(1);
    final epitaph = state.evaluateLeadershipEpitaph();
    final accent = isVictory ? state.playerColor : Colors.redAccent;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660, maxHeight: 530),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF161F2E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.3),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(
                isVictory
                    ? Icons.emoji_events_rounded
                    : Icons.history_edu_rounded,
                size: 44,
                color: accent,
              ),
              const SizedBox(height: 6),
              Text(
                isVictory ? 'WARISAN BAHASA DUNIA' : 'AKHIR PERJALANAN BAHASA',
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                epitaph.$1.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: accent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                epitaph.$2,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.35,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F141C),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryStat(
                      label: 'Tanggal',
                      value: dateFormat.format(state.currentDate),
                    ),
                    _SummaryStat(
                      label: 'Semua Penutur',
                      value:
                      '${numberFormat.format(state.totalSpeakers)} ($exposurePct%)',
                    ),
                    _SummaryStat(
                      label: 'Kemahiran (Fasih+L1)',
                      value: '$fluencyPct%',
                    ),
                    _SummaryStat(
                      label: 'Sekutu PBB',
                      value: '${state.councilAllyVotes} Negara',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'CATATAN SEJARAH PERKEMBANGAN BAHASA:',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70),
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F141C),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    itemCount: state.chronicleLog.length,
                    itemBuilder: (context, idx) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '• ${state.chronicleLog[idx]}',
                          style: const TextStyle(
                              fontSize: 10, color: Colors.white60),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 11),
                ),
                onPressed: onRestart,
                child: const Text(
                  'Mulai Kampanye Bahasa Baru',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 9.5, color: Colors.white38)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}