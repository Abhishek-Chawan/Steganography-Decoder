// lib/presentation/widgets/audio_controls.dart
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class AudioControls extends StatefulWidget {
  const AudioControls({super.key});

  @override
  State<AudioControls> createState() => _AudioControlsState();
}

class _AudioControlsState extends State<AudioControls> {
  final player = AudioPlayer();
  bool isPlaying = false;

  Future<void> _togglePlay() async {
    if (isPlaying) {
      await player.stop();
    } else {
      await player.setAsset('assets/hidden_message.wav');
      player.play();
    }
    setState(() => isPlaying = !isPlaying);
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _togglePlay,
      icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
      label: Text(isPlaying ? "Stop Audio" : "Play Audio"),
    );
  }
}
