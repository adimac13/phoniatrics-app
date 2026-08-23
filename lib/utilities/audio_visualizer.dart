import 'dart:ffi' hide Size;
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';


class AudioVisualizer extends StatefulWidget {
  final String audioFileURL;
  AudioVisualizer({super.key, required this.audioFileURL});
  PlayerController playerController = PlayerController();

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();

  Future <void> start() async {
    playerController.startPlayer();
  }
}

class _AudioVisualizerState extends State<AudioVisualizer> {
  
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await widget.playerController.preparePlayer(path: widget.audioFileURL, shouldExtractWaveform: true);

    if(mounted){
      setState(() {
        _isReady = true;
      });
    }
  }


  @override
  void dispose() {
    widget.playerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isReady ?  AudioFileWaveforms(size: Size(MediaQuery.of(context).size.width, 100), 
    playerController: widget.playerController,
    enableSeekGesture: true,
    playerWaveStyle: const PlayerWaveStyle(
      fixedWaveColor: Colors.grey,
      liveWaveColor: Colors.white,
    ),
    ) : CircularProgressIndicator();
  }


}
