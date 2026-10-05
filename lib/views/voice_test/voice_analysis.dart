import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';

class AnalysisView extends StatefulWidget {
  final String? recordingPath;
  const AnalysisView({super.key, this.recordingPath});

  @override
  State<AnalysisView> createState() => _AnalysisViewState();
}

class _AnalysisViewState extends State<AnalysisView> {
  final PlayerController playerController= PlayerController();
  String path = "None";
  bool isReady = false;

  Future <void> _initPlayer() async{
    await playerController.preparePlayer(path: widget.recordingPath!, shouldExtractWaveform: false); //had to change to false so that it does not freeze, idk why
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
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    final path = widget.recordingPath!;
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: "Badanie głosu", titleENG: "Voice test"),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [SettingsScope.of(context).color1.color, SettingsScope.of(context).color2.color],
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