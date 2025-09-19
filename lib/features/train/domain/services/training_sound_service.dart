import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

/// Service for managing training-related sound effects
class TrainingSoundService {
  static final TrainingSoundService _instance = TrainingSoundService._internal();
  factory TrainingSoundService() => _instance;
  TrainingSoundService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();

  /// Play the level-up sound effect for rest between sets completion
  Future<void> playRestBetweenSetsCompleteSound() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(
        AssetSource('Sounds/level-up-01.mp3'),
        mode: PlayerMode.lowLatency,
      );
    } catch (e) {
      debugPrint('Error playing rest complete sound: $e');
    }
  }

  /// Dispose the audio player when not needed
  void dispose() {
    _audioPlayer.dispose();
  }
}