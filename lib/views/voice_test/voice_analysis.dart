import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class AnalysisView extends StatefulWidget {
  final String? recordingPath;
  const AnalysisView({super.key, this.recordingPath});

  @override
  State<AnalysisView> createState() => _AnalysisViewState();
}

class _AnalysisViewState extends State<AnalysisView> {
  final PlayerController playerController = PlayerController();
  String path = "None";
  bool isReady = false;

  Future<void> _initPlayer() async {
    await playerController.preparePlayer(
      path: widget.recordingPath!,
      shouldExtractWaveform: false,
    ); //had to change to false so that it does not freeze, idk why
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
    final path = widget.recordingPath!; // Path to the recorded audio file

    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: "Badanie głosu",
        titleENG: "Voice test",
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              SettingsScope.of(context).color1.color,
              SettingsScope.of(context).color2.color,
            ],
          ),
        ),

        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(15.0),
            child: Container(
              padding: const EdgeInsets.all(15.0),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(70),
                    spreadRadius: 6,
                    blurRadius: 10,
                    offset: Offset(0, 6),
                  ),
                ],
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TitleText(
                        textPL: "To twój głos",
                        textENG: "Here is your voice!",
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shadowColor: Colors.black,
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () async {
                          await playerController.startPlayer();
                        },
                        child: Heading1Text(
                          textPL: "Odtwórz",
                          textENG: "Play",
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  Center(
                    child: FractionallySizedBox(
                      widthFactor: 0.8,
                      child: Container( // TODO Add making spectrogram, than waiting indicator for that method
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          image: DecorationImage(
                            image: AssetImage(
                              'assets/spectrograms_test/healthy.png',
                            ),
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                    ),
                  ),

                  Center(
                    child: Heading2Text(
                      textPL: "Spektrogram Mela",
                      textENG: "Mel Spectrogram",
                      fontstyle: FontStyle.italic,
                    ),
                  ),

                  SizedBox(height: 40),

                  // TODO Let all below appear only after the spectrogram is generated

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color.fromARGB(255, 224, 112, 112),
                            shadowColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            
                          },
                            child: Heading1Text(
                              textPL: "Analiza prosta",
                              textENG: "Basic analysis",
                              color: Colors.white,
                              textAlign: TextAlign.center,
                            ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 224, 112, 112),
                            shadowColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            
                          },

                            child: Heading1Text(
                              textPL: "Analiza rozszerzona",
                              textENG: "Advanced analysis",
                              color: Colors.white,
                              textAlign: TextAlign.center,
                            ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
