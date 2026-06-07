import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/audio_player_service.dart';
import 'package:phoniatrics_app/utilities/audio_recorder_service.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';

class CheckingView extends StatefulWidget {
  final LanguageState? languageState;
  const CheckingView({super.key, this.languageState});

  @override
  State<CheckingView> createState() => _CheckingViewState();
}

class _CheckingViewState extends State<CheckingView> {

  final AudioRecorderService audioRecorderService = AudioRecorderService();
  final AudioPlayerService audioPlayerService = AudioPlayerService();

  bool isRecording = false, isPlaying = false;

  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: "Badanie głosu", titleENG: "Voice test", languageState: widget.languageState),
      floatingActionButton: _recordingButton(),
      body: _buildUI(),

    );
  }

  Widget _buildUI(){
    return SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (audioRecorderService.recordingPath != null) MaterialButton(onPressed: () async {
            if (audioPlayerService.playing){
              audioPlayerService.stopPlaying();
              setState(() {
                isPlaying = false;
              });
            }else{
              setState(() {
                isPlaying = true;
              });
              await audioPlayerService.startPlaying(audioRecorderService.recordingPath);
              if (mounted){
              setState(() {
                isPlaying = false;
              });
              }

            }
          }, 
            color: Theme.of(context).colorScheme.primary,
            child: Text(isPlaying ? "Stop" : "Start",
              style: const TextStyle(
                color: Colors.white,
                    ),
                  ),
          ),
          if (audioRecorderService.recordingPath == null) const Text("No recording found.")
        ],
      )
    );
  }

  Widget _recordingButton(){
    return FloatingActionButton(onPressed: () async {
      if(isRecording){
        await audioRecorderService.stopRecording();
        setState(() {
            isRecording = false;
        });
      }else{
        await audioRecorderService.startRecording();
        setState(() {
            isRecording = true;
        });
      }
    },
    child: Icon(isRecording ? Icons.stop : Icons.mic,));
  }

}
