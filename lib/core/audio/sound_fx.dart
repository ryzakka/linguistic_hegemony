import 'package:flutter/services.dart';
import '../../features/map/domain/map_event.dart';

class SoundFX {
  /// Memainkan efek suara sistem & getaran taktil khas untuk tiap jenis gelembung
  static Future<void> playBubblePop(BubbleType type) async {
    switch (type) {
      case BubbleType.origin:
        await HapticFeedback.heavyImpact();
        await SystemSound.play(SystemSoundType.click);
        break;
      case BubbleType.trend:
        await HapticFeedback.lightImpact();
        await SystemSound.play(SystemSoundType.click);
        break;
      case BubbleType.purism:
      case BubbleType.rivalBacklash:
        await HapticFeedback.vibrate();
        await SystemSound.play(SystemSoundType.alert);
        break;
      case BubbleType.dialectWarning:
        await HapticFeedback.mediumImpact();
        await SystemSound.play(SystemSoundType.click);
        break;
    }
  }

  static Future<void> playSelectCountry() async {
    await HapticFeedback.selectionClick();
  }

  static Future<void> playUnlockTech() async {
    await HapticFeedback.mediumImpact();
    await SystemSound.play(SystemSoundType.click);
  }
}