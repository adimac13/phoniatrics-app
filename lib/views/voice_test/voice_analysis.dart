import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/voice_test/ai_model.dart';

class AnalysisView extends StatefulWidget {
  final String? recordingPath;
  const AnalysisView({super.key, this.recordingPath});

  @override
  State<AnalysisView> createState() => _AnalysisViewState();
}

class _AnalysisViewState extends State<AnalysisView> {
  final PlayerController playerController = PlayerController();
  String path = "None";
  bool isReady = false, isAnalyzing = false;
  final AIModel aiModel = AIModel();
  bool? isHealthy;
  double _confidence = 0.0;

  Future<void> _initPlayer() async {
    await playerController.preparePlayer(
      path: widget.recordingPath!,
      shouldExtractWaveform: false,
    ); //had to change to false so that it does not freeze, idk why
    await playerController.setFinishMode(finishMode: FinishMode.pause);
    aiModelInit();
  }

  Future<void> aiModelInit() async {
    await aiModel.init();
    setState(() {
      isReady = true;
    });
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
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(15.0),
            child: Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(70),
                    spreadRadius: 6,
                    blurRadius: 10,
                    offset: const Offset(0, 6),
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
                      AppText.title(
                        textPL: "To twój głos",
                        textENG: "Here is your voice!",
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shadowColor: Colors.black,
                          elevation: 5,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () async {
                          await playerController.startPlayer();
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            AppText.heading1(
                              textPL: "Odtwórz",
                              textENG: "Play",
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  Center(
                    child: FractionallySizedBox(
                      widthFactor: 1.0,
                      child: Column(
                        children: [
                          Container(
                            // TODO Add making spectrogram, than waiting indicator for that method
                            height: 230,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.grey.shade300,
                                width: 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: InteractiveViewer(
                                child: Image.asset(
                                  'assets/spectrograms_test/pathological.png',
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            margin: EdgeInsets.only(top: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.grey.shade300,
                                width: 0.8,
                              ),
                            ),
                            child: AppText.heading2(
                              textPL: "Spektrogram Mela",
                              textENG: "Mel Spectrogram",
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 40),

                  // TODO Let all below appear only after the spectrogram is generated
                  if (!isReady)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          AppText.heading1(
                            textPL: "Ładuję model SI...",
                            textENG: "Loading AI model...",
                          ),
                        ],
                      ),
                    ),

                  if (isReady)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor
                                  .withAlpha(130),
                              shadowColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {},
                            icon: const Icon(
                              Icons.speed_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            label: AppText.heading1(
                              textPL: "Analiza prosta",
                              textENG: "Basic analysis",
                              color: Colors.white,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor
                                  .withAlpha(130),
                              shadowColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 4,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                              setState(() {
                                isAnalyzing = true;
                              });
                              await performAdvancedAnalysis();
                              setState(() {
                                isAnalyzing = false;
                              });
                            },

                            icon: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            label: AppText.heading1(
                              textPL: "Analiza rozszerzona",
                              textENG: "Advanced analysis",
                              color: Colors.white,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),

                  SizedBox(height: 25),

                  if (isAnalyzing) CircularProgressIndicator(),

                  if (!isAnalyzing && isHealthy != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: isHealthy!
                            ? const Color.fromARGB(255, 209, 244, 212)
                            : const Color.fromARGB(255, 248, 229, 232),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isHealthy!
                              ? const Color.fromARGB(255, 165, 214, 167)
                              : const Color.fromARGB(255, 239, 154, 154),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isHealthy! ? Colors.green : Colors.red)
                                .withAlpha(100),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isHealthy!
                                ? Icons.check_circle_rounded
                                : Icons.error_outline_rounded,
                            color: isHealthy!
                                ? const Color.fromARGB(255, 46, 125, 50)
                                : const Color.fromARGB(255, 198, 40, 40),
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText.heading1(
                                  textPL: isHealthy!
                                      ? "Twój głos jest zdrowy"
                                      : "Twój głos jest chory",
                                  textENG: isHealthy!
                                      ? "Your voice is healthy"
                                      : "Your voice is pathological",
                                  color: isHealthy!
                                      ? const Color.fromARGB(255, 27, 94, 32)
                                      : const Color.fromARGB(255, 183, 28, 28),
                                ),
                                const SizedBox(height: 8),
                                AppText.heading2(
                                  textPL: "Pewność: ${(_confidence * 100).toStringAsFixed(2)}%",
                                  textENG: "Confidence: ${(_confidence * 100).toStringAsFixed(2)}%",
                                  color: isHealthy!
                                      ? const Color.fromARGB(255, 27, 94, 32)
                                      : const Color.fromARGB(255, 183, 28, 28),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> performAdvancedAnalysis() async {
    if (widget.recordingPath == null || widget.recordingPath!.isEmpty) {
      return;
    }
    final logits = await aiModel.run(widget.recordingPath!);
    if (logits.isEmpty) {
      return; 
    }
    isHealthy = logits[0] > logits[1];
    _confidence = isHealthy! ? logits[0] : logits[1];


  }
}
