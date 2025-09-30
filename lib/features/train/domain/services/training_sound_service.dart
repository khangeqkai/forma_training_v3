import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

/// Service for managing training-related sound effects
/// This is a singleton that lives for the app lifetime - do not dispose
class TrainingSoundService {
  static final TrainingSoundService _instance = TrainingSoundService._internal();
  factory TrainingSoundService() => _instance;
  TrainingSoundService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();

  /// Play the correct sound effect for rest between sets completion
  Future<void> playRestBetweenSetsCompleteSound() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(
        AssetSource('Sounds/456162__bwg2020__correct-2.wav'),
        mode: PlayerMode.lowLatency,
      );
    } catch (e) {
      debugPrint('Error playing rest complete sound: $e');
    }
  }

  // Note: No dispose method - this singleton lives for the app lifetime
}