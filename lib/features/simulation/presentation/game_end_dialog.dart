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
    final hegemonyPct = (state.globalHegemonyProgress * 100).toStringAsFixed(1);
    final epitaph = state.evaluateLeadershipEpitaph();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650, maxHeight: 520),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF161F2E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isVictory ? const Color(0xFF00ADB5) : Colors.redAccent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (isVictory ? const Color(0xFF00ADB5) : Colors.redAccent)
                    .withValues(alpha: 0.3),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(
                isVictory
                    ? Icons.emoji_events
                    : Icons.sentiment_very_dissatisfied,
                size: 46,
                color: isVictory ? const Color(0xFF00ADB5) : Colors.redAccent,
              ),
              const SizedBox(height: 8),
              Text(
                epitaph.$1.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: isVictory ? const Color(0xFF00ADB5) : Colors.redAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                epitaph.$2,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.white60),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F141C),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryStat(
                      label: 'Tanggal Berakhir',
                      value: dateFormat.format(state.currentDate),
                    ),
                    _SummaryStat(
                      label: 'Total Penutur',
                      value: numberFormat.format(state.totalSpeakers),
                    ),
                    _SummaryStat(
                      label: 'Tingkat Hegemoni',
                      value: '$hegemonyPct%',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'KRONIK UTAMA KAMPANYE:',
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
                              fontSize: 10, color: Colors.white54),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  isVictory ? const Color(0xFF00ADB5) : Colors.redAccent,
                  foregroundColor: Colors.black,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 11),
                ),
                onPressed: onRestart,
                child: const Text(
                  'Mulai Permainan Baru',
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
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}