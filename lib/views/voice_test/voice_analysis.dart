import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';

import 'package:phoniatrics_app/utilities/language_state.dart';

class AnalysisView extends StatefulWidget {
  final LanguageState? languageState;
  final String? recordingPath;
  const AnalysisView({super.key, this.languageState, this.recordingPath});

  @override
  State<AnalysisView> createState() => _AnalysisViewState();
}

class _AnalysisViewState extends State<AnalysisView> {
  late final PlayerController playerController;
  String path = "None";
  bool isReady = false;

  Future <void> _initPlayer() async{
    playerController = PlayerController();
    await playerController.preparePlayer(path: widget.recordingPath!, shouldExtractWaveform: true);
    await playerController.setFinishMode(finishMode: FinishMode.pause);
  }

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  @override
  void dispose() {
    playerController.dispose();
    super.dispose();
  }
  
  // TODO Nice chart to show the quality of voice => https://app.flchart.dev/#/gauge
  
  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';
    final path = widget.recordingPath!;
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: "Badanie głosu", titleENG: "Voice test", languageState: widget.languageState),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7FAFF), Color.fromARGB(255, 223, 108, 127)],
          ),
        ),
        child: Center(
          child: Column(
            spacing: 20,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isPolish ? "To twój głos!" : "Here is your voice!",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                )),
              ElevatedButton(
                onPressed: () async{
                  await playerController.startPlayer();
                }, 
                child: Text(isPolish ? "Odtwórz" : "Play")),
                Text("Path: $path")

            ],
          ),
        ),
      ),
    );
  }
}