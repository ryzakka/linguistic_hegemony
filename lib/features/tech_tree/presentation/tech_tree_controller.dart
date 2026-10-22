import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../simulation/domain/difficulty_profile.dart';
import '../../simulation/domain/language_family.dart';
import '../../simulation/presentation/game_controller.dart';
import '../domain/initial_tech_tree.dart';
import '../domain/tech_node.dart';
import '../../simulation/domain/game_state.dart';

final techTreeProvider =
StateNotifierProvider<TechTreeController, List<TechNode>>((ref) {
  return TechTreeController(ref);
});

class TechTreeController extends StateNotifier<List<TechNode>> {
  final Ref _ref;

  TechTreeController(this._ref) : super(defaultTechTree);

  void resetTechTree() {
    state = defaultTechTree;
  }

  /// Memulihkan simpanan (termasuk memetakan ID simpul versi lama agar aman).
  void restoreTechTree(List<String> unlockedIds) {
    final normalized = <String>{...unlockedIds};
    if (normalized.contains('ling_phonetic_script')) {
      normalized.add('ling_lexicon_codex');
    }
    if (normalized.contains('ling_genderless')) {
      normalized.add('ling_pedagogical_grammar');
    }
    if (normalized.contains('ling_svo_syntax') ||
        normalized.contains('ling_loanword_sponge')) {
      normalized.add('ling_loanword_matrix');
    }
    if (normalized.contains('ling_analytic_verbs')) {
      normalized.add('ling_technical_neologism');
    }
    if (normalized.contains('inst_diaspora_hubs') ||
        normalized.contains('vec_short_video_memes')) {
      normalized.add('vec_rail_telegraph');
    }
    if (normalized.contains('inst_trade_contracts')) {
      normalized.add('vec_maritime_shipping');
    }
    if (normalized.contains('vec_music_streaming')) {
      normalized.add('vec_radio_gramophone');
    }
    if (normalized.contains('inst_aviation_protocol') ||
        normalized.contains('vec_webnovel_comics')) {
      normalized.add('vec_commercial_aviation');
    }

    state = defaultTechTree.map((node) {
      if (normalized.contains(node.id)) {
        return node.copyWith(isUnlocked: true);
      }
      return node;
    }).toList();
  }

  /// Apakah simpul ini mendapat diskon -25% karena sinergi dengan Setup Awal?
  String? getDoctrineSynergyReason(TechNode node) {
    final s = _ref.read(gameControllerProvider);
    switch (s.doctrine) {
      case LanguageDoctrine.tradePidgin:
        if (const {
          'vec_maritime_shipping',
          'inst_maritime_law',
          'ling_slang_flexibility',
          'soc_culinary_tourism',
        }.contains(node.id)) {
          return 'Sinergi Doktrin Pidgin Niaga (-25% CIP)';
        }
        break;
      case LanguageDoctrine.sacredLiturgical:
        if (const {
          'ling_lexicon_codex',
          'vec_literary_nobel',
          'soc_folklore_translation',
          'soc_interfaith_liturgy',
        }.contains(node.id)) {
          return 'Sinergi Doktrin Bahasa Kitab (-25% CIP)';
        }
        break;
      case LanguageDoctrine.popSlang:
        if (const {
          'vec_radio_gramophone',
          'vec_global_pop_wave',
          'vec_fansub_network',
          'vec_dubbing_monopoly',
        }.contains(node.id)) {
          return 'Sinergi Doktrin Gelombang Pop (-25% CIP)';
        }
        break;
      case LanguageDoctrine.technocratic:
        if (const {
          'ling_technical_neologism',
          'ling_typewriter_unicode',
          'inst_academic_journals',
          'inst_code_llm_corpus',
        }.contains(node.id)) {
          return 'Sinergi Doktrin Teknokrat (-25% CIP)';
        }
        break;
      case LanguageDoctrine.imperialDecree:
        if (const {
          'vec_rail_telegraph',
          'inst_consular_schools',
          'inst_school_mandate',
          'inst_un_treaty',
        }.contains(node.id)) {
          return 'Sinergi Doktrin Dekrit Imperial (-25% CIP)';
        }
        break;
    }
    return null;
  }

  /// Apakah simpul ini dibuka mendahului tahun eranya (Riset Pelopor)?
  bool isAheadOfEra(TechNode node) {
    final year = _ref.read(gameControllerProvider).currentDate.year;
    return year < node.requiredYear;
  }

  int getEffectiveCost(TechNode node) {
    final gameState = _ref.read(gameControllerProvider);
    final unlockedCount = state.where((n) => n.isUnlocked).length;
    final profile = DifficultyProfile.of(gameState.difficulty);

    double raw = (node.cost + (unlockedCount * 2.5)) * profile.techCostMult;
    if (getDoctrineSynergyReason(node) != null) {
      raw *= 0.75; // Diskon 25% sinergi Setup Awal
    }
    if (gameState.currentDate.year < node.requiredYear) {
      raw *= 1.40; // Biaya Riset Pelopor (+40% jika mendahului zaman)
    }
    return raw.round().clamp(1, 999);
  }

  int getRefundAmount(TechNode node) {
    return (node.cost * 0.5).round();
  }

  bool canUnlockNode(TechNode node, double currentPrestige) {
    if (_ref.read(gameControllerProvider).status != GameStatus.playing) {
      return false;
    }
    if (node.isUnlocked) return false;
    if (currentPrestige < node.requiredPrestige) return false;
    return node.prerequisites.every(
          (reqId) => state.firstWhere((n) => n.id == reqId).isUnlocked,
    );
  }

  bool canRevertNode(TechNode node) {
    if (_ref.read(gameControllerProvider).status != GameStatus.playing) {
      return false;
    }
    if (!node.isUnlocked || !node.canRevert) return false;
    final hasDependentUnlocked = state.any(
          (other) => other.isUnlocked && other.prerequisites.contains(node.id),
    );
    return !hasDependentUnlocked;
  }

  void _triggerAutoSave() {
    _ref.read(gameControllerProvider.notifier).saveNow();
  }

  bool unlockNode(String nodeId) {
    final index = state.indexWhere((n) => n.id == nodeId);
    if (index == -1) return false;

    final node = state[index];
    final gameState = _ref.read(gameControllerProvider);

    if (!canUnlockNode(node, gameState.globalPrestige)) return false;

    final effectiveCost = getEffectiveCost(node);
    final gameCtrl = _ref.read(gameControllerProvider.notifier);

    if (gameCtrl.spendPoints(effectiveCost)) {
      final updated = List<TechNode>.from(state);
      updated[index] = node.copyWith(isUnlocked: true);
      state = updated;

      gameCtrl.applyTechNode(node);
      final tagInfo =
      node.unlockTag != null ? ' [${node.unlockTag}]' : '';
      gameCtrl.addCustomNews('Inovasi Diaktifkan: "${node.title}"$tagInfo');
      _triggerAutoSave();
      return true;
    }
    return false;
  }

  bool revertNode(String nodeId) {
    final index = state.indexWhere((n) => n.id == nodeId);
    if (index == -1) return false;

    final node = state[index];
    if (!canRevertNode(node)) return false;

    final refund = getRefundAmount(node);
    final updated = List<TechNode>.from(state);
    updated[index] = node.copyWith(isUnlocked: false);
    state = updated;

    final gameCtrl = _ref.read(gameControllerProvider.notifier);
    gameCtrl.refundPoints(refund);
    gameCtrl.revertTechNode(node);
    gameCtrl
        .addCustomNews('Sifat Dicabut (Revert): "${node.title}" (+$refund CIP)');
    _triggerAutoSave();
    return true;
  }
}