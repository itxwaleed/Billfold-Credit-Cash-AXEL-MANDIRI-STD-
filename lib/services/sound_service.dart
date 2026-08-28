import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _soundEnabled = true;

  static bool get isSoundEnabled => _soundEnabled;

  static void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  static Future<void> playIncomeSound() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/income.wav'));
    } catch (e) {
      debugPrint('Error playing income sound: $e');
    }
  }

  static Future<void> playExpenseSound() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/expense.wav'));
    } catch (e) {
      debugPrint('Error playing expense sound: $e');
    }
  }

  static Future<void> playClickSound() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/click.wav'));
    } catch (e) {
      debugPrint('Error playing click sound: $e');
    }
  }
}
