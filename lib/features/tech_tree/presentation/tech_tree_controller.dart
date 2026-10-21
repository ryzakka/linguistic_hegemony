import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../simulation/domain/difficulty_profile.dart';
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

  void restoreTechTree(List<String> unlockedIds) {
    state = defaultTechTree.map((node) {
      if (unlockedIds.contains(node.id)) {
        return node.copyWith(isUnlocked: true);
      }
      return node;
    }).toList();
  }

  int getEffectiveCost(TechNode node) {
    final unlockedCount = state.where((n) => n.isUnlocked).length;
    final profile =
    DifficultyProfile.of(_ref.read(gameControllerProvider).difficulty);
    return ((node.cost + (unlockedCount * 3)) * profile.techCostMult).round();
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
      gameCtrl.addCustomNews('Evolusi Diaktifkan: "${node.title}"');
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
    gameCtrl.addCustomNews('Sifat Dicabut (Revert): "${node.title}" (+$refund CIP)');
    _triggerAutoSave();
    return true;
  }
}