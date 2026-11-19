import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/classifiers/cnn_model.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_assessment_chart.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_parameter_chart.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_result_card.dart';

class VoiceAnalysisView extends StatefulWidget {
  final String? recordingPath;
  const VoiceAnalysisView({super.key, this.recordingPath});

  @override
  State<VoiceAnalysisView> createState() => _VoiceAnalysisViewState();
}

class _VoiceAnalysisViewState extends State<VoiceAnalysisView> {
  final PlayerController playerController = PlayerController();
  bool isReady = false, isAnalyzing = false;
  late final VoiceClassifier advancedClassifier;

  bool? isHealthy;
  double _confidence = 0.0, subjectiveScore = 0.0;

  Future<void> _initPlayer() async {
    await playerController.preparePlayer(
      path: widget.recordingPath!,
      shouldExtractWaveform: false,
    );
    await playerController.setFinishMode(finishMode: FinishMode.pause);
  }

  Future<void> _initClassifier() async {
    await advancedClassifier.loadClassifier();
  }

  @override
  void initState() {
    super.initState();
    _initPlayer();
    advancedClassifier = CNNModel();
    _initClassifier().then((_) {
      setState(() {
        isReady = true;
      });
    });
  }

  @override
  void dispose() {
    playerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: "Badanie głosu",
        titleENG: "Voice test",
      ),
      body: AppBackground(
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

                  if (isAnalyzing) CircularProgressIndicator(),

                  if (!isAnalyzing && isHealthy != null) ...[
                    const SizedBox(height: 30),
                    VoiceResultCard(
                      isHealthy: isHealthy!,
                      confidence: _confidence,
                    ),
                    SizedBox(height: 25),
                    VoiceAssessmentChart(subjectiveScore: subjectiveScore),
                    SizedBox(height: 20),
                    VoiceParameterChart(
                      namePL: "Jitter",
                      nameENG: "Jitter",
                      min: 0,
                      max: 3,
                      refMin: 0,
                      refMax: 1.04,
                      value: 1.0,
                    ),
                    SizedBox(height: 20),
                    VoiceParameterChart(
                      namePL: "Shimmer",
                      nameENG: "Shimmer",
                      min: 0,
                      max: 4,
                      refMin: 0,
                      refMax: 3.81,
                      value: 1.2,
                    ),
                    SizedBox(height: 20),
                    VoiceParameterChart(
                      namePL: "HNR",
                      nameENG: "HNR",
                      min: 0,
                      max: 30,
                      refMin: 15,
                      refMax: 30,
                      value: 21.2,
                    ),
                  ],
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

    final VoiceAnalysisResult? voiceAnalysisResult = await advancedClassifier
        .run(widget.recordingPath!);

    if (voiceAnalysisResult == null) {
      return;
    }

    //TODO there should be two global results: one for basic and one for advanced analysis
    setState(() {
      isHealthy = voiceAnalysisResult.isHealthy;
      _confidence = voiceAnalysisResult.confidence!;
      subjectiveScore = voiceAnalysisResult.subjectiveScore!;
    });
  }
}
