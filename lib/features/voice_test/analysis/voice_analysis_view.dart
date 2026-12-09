/// Screen for playing back a voice recording, viewing its spectrogram and
/// running basic or advanced voice analysis.
library;

import 'dart:io';

import 'package:video_player/video_player.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/classifiers/advanced/cnn_model.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/classifiers/basic/praat_model.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/spectrogram_image.dart';
import 'package:phoniatrics_app/features/voice_test/history/voice_parameters_score_history.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_analysis_report.dart';
import 'package:phoniatrics_app/features/voice_test/instructions/voice_instructions_view.dart';

/// Displays the recorded voice sample, its Mel spectrogram and controls to
/// run voice classification analyses.
class VoiceAnalysisView extends StatefulWidget {
  final String? recordingPath;

  /// Creates a [VoiceAnalysisView] for the audio file at [recordingPath].
  const VoiceAnalysisView({super.key, this.recordingPath});

  /// Creates the mutable state for this widget.
  @override
  State<VoiceAnalysisView> createState() => _VoiceAnalysisViewState();
}

/// State for [VoiceAnalysisView].
class _VoiceAnalysisViewState extends State<VoiceAnalysisView> {
  VideoPlayerController? playerController;
  bool areClassifiersReady = false,
      isAnalyzing = false,
      isSpectrogramReady = false,
      isPlayerReady = false,
      isRecordingValid = false;
  late final VoiceClassifier advancedClassifier;
  late final VoiceClassifier basicClassifier;
  VoiceAnalysisResult? voiceAnalysisResult;
  Map<String, dynamic>? recordingCheckResult;
  Future<Map<String, dynamic>?>? _recordingCheckFuture;

  /// Validates the recording with [PraatModel.checkRecording] and shows an
  /// error dialog if quality criteria are not met.
  Future<Map<String, dynamic>?> _checkRecording() async {
    final result = await PraatModel.checkRecording(widget.recordingPath);
    if (result == null) return null;

    if (mounted) {
      setState(() {
        recordingCheckResult = result.check;
      });

      if (result.reasonsPL.isNotEmpty) {
        _showInvalidRecordingDialog(result.reasonsPL, result.reasonsENG);
      } else {
        setState(() {
          isRecordingValid = true;
        });
      }
    }
    return result.check;
  }

  /// Displays a non-dismissible dialog listing [reasonsPL] and [reasonsENG]
  /// why the recording is invalid and navigates back on acknowledgment.
  Future<void> _showInvalidRecordingDialog(
    List<String> reasonsPL,
    List<String> reasonsENG,
  ) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: AppText.heading1(
              textPL: 'Nieprawidłowe nagranie',
              textENG: 'Invalid recording',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.heading2(
                  textPL:
                      'Nagranie nie spełnia wymaganych kryteriów i powinno zostać powtórzone.',
                  textENG:
                      'The recording does not meet the required criteria and should be recorded again.',
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < reasonsPL.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: AppText.heading3(
                      textPL: '• ${reasonsPL[i]}',
                      textENG: '• ${reasonsENG[i]}',
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  if (!mounted) return;
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const VoiceInstructionsView(),
                      ),
                    );
                  }
                },
                child: AppText.heading2(
                  textPL: 'Rozumiem',
                  textENG: 'Understood',
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Initializes [playerController] for playing back the recorded audio file.
  Future<void> _initPlayer() async {
    final path = widget.recordingPath;
    if (path == null || path.isEmpty) return;
    try {
      final controller = VideoPlayerController.file(File(path));
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      playerController = controller;
      setState(() {
        isPlayerReady = true;
      });
    } catch (e) {
      debugPrint('[VoiceAnalysisView] Player unavailable: $e');
    }
  }

  /// Waits for recording validation and generates the Mel spectrogram image.
  Future<void> _initSpectrogram() async {
    await _recordingCheckFuture;
    if (!mounted) return;
    await SpectrogramImage.generate(widget.recordingPath!);
    if (mounted) {
      setState(() {
        isSpectrogramReady = true;
      });
    }
  }

  /// Instantiates and loads both the basic Praat and advanced CNN classifiers.
  Future<void> _initClassifier() async {
    advancedClassifier = CNNModel(
      getRecordingCheck: () => recordingCheckResult,
    );
    await advancedClassifier.loadClassifier();
    if (mounted) {
      basicClassifier = PraatModel(
        context: context,
        getRecordingCheck: () => recordingCheckResult,
      );
    }
    await basicClassifier.loadClassifier();
    if (mounted) {
      setState(() {
        areClassifiersReady = true;
      });
    }
  }

  /// Starts recording validation, audio player setup, classifier loading and
  /// spectrogram generation.
  @override
  void initState() {
    super.initState();
    _recordingCheckFuture = _checkRecording();
    _initPlayer();
    _initClassifier();
    _initSpectrogram();
  }

  /// Disposes the player and classifiers, then deletes the temporary recording.
  @override
  void dispose() {
    playerController?.dispose();
    advancedClassifier.dispose();
    basicClassifier.dispose();
    deleteRecording();
    super.dispose();
  }

  /// Deletes the temporary audio file at `widget.recordingPath`, returning
  /// `1` if deleted, `0` if missing or `-1` on error.
  Future<int> deleteRecording() async {
    try {
      final file = File(widget.recordingPath!);
      if (await file.exists()) {
        await file.delete();
        debugPrint("Recording deleted successfully.");
        return 1;
      }
      debugPrint("Recording not found.");
      return 0;
    } catch (e) {
      debugPrint("Error deleting recording: $e");
      return -1;
    }
  }

  /// Builds the playback header, spectrogram preview, analysis buttons and
  /// report section.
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
                          if (mounted &&
                              isPlayerReady &&
                              playerController != null) {
                            await playerController!.seekTo(Duration.zero);
                            await playerController!.play();
                          }
                        },
                        child: Row(
                          // If the player is ready, show the play button
                          children: isPlayerReady
                              ? [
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
                                ]
                              : [
                                  // If the player is not ready, show loading indicator
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  SpectrogramImage(isSpectrogramReady: isSpectrogramReady),

                  SizedBox(height: 40),

                  areClassifiersReady
                      ? Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context)
                                      .primaryColor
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
                                onPressed: isRecordingValid && !isAnalyzing
                                    ? () async {
                                        setState(() {
                                          voiceAnalysisResult = null;
                                          isAnalyzing = true;
                                        });
                                        await performBasicAnalysis();
                                      }
                                    : null,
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
                                  backgroundColor: Theme.of(context)
                                      .primaryColor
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
                                onPressed: isRecordingValid && !isAnalyzing
                                    ? () async {
                                        setState(() {
                                          voiceAnalysisResult = null;
                                          isAnalyzing = true;
                                        });
                                        await performAdvancedAnalysis();
                                      }
                                    : null,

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
                        )
                      : Center(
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

                  const SizedBox(height: 30),

                  isAnalyzing
                      ? CircularProgressIndicator()
                      : voiceAnalysisResult != null
                      ? VoiceAnalysisReport(
                          voiceAnalysisResult: voiceAnalysisResult!,
                        )
                      : Container(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Runs both basic and advanced classifiers, combines their verdicts and
  /// confidences and stores the resulting voice parameters score.
  Future<void> performAdvancedAnalysis() async {
    VoiceAnalysisResult concatenateResults(
      VoiceAnalysisResult basic,
      VoiceAnalysisResult advanced,
    ) {
      final bool? combinedIsHealthy =
          (basic.isHealthy != null && basic.isHealthy == advanced.isHealthy)
              ? basic.isHealthy
              : null;

      double? combinedConfidence;
      if (combinedIsHealthy != null) {
        if (basic.confidence != null && advanced.confidence != null) {
          combinedConfidence =
              (0.7 * basic.confidence! + 0.3 * advanced.confidence!)
                  .clamp(0.0, 1.0);
        } else {
          combinedConfidence = basic.confidence ?? advanced.confidence;
        }
      }

      return VoiceAnalysisResult(
        isHealthy: combinedIsHealthy,
        confidence: combinedConfidence,
        voiceParametersScore: basic.voiceParametersScore,
        acousticParameters: basic.acousticParameters,
        basicIsHealthy: basic.isHealthy,
        advancedIsHealthy: advanced.isHealthy,
      );
    }

    if (widget.recordingPath == null || widget.recordingPath!.isEmpty) {
      setState(() {
        isAnalyzing = false;
      });
      return;
    }

    await _recordingCheckFuture;

    final VoiceAnalysisResult? basicResult = await basicClassifier.run(
      widget.recordingPath!,
    );

    final VoiceAnalysisResult? advancedResult = await advancedClassifier.run(
      widget.recordingPath!,
    );

    if (basicResult == null || advancedResult == null) {
      setState(() {
        isAnalyzing = false;
      });
      return;
    }

    final VoiceAnalysisResult finalResult = concatenateResults(
      basicResult,
      advancedResult,
    );
    if (finalResult.voiceParametersScore != null) {
      await storeVoiceParametersScore(finalResult.voiceParametersScore!);
    }
    setState(() {
      voiceAnalysisResult = finalResult;
      isAnalyzing = false;
    });
  }

  /// Runs the basic Praat classifier on the recording and stores the
  /// resulting voice parameters score.
  Future<void> performBasicAnalysis() async {
    if (widget.recordingPath == null || widget.recordingPath!.isEmpty) {
      setState(() {
        isAnalyzing = false;
      });
      return;
    }

    await _recordingCheckFuture;

    final VoiceAnalysisResult? result = await basicClassifier.run(
      widget.recordingPath!,
    );

    if (result == null) {
      setState(() {
        isAnalyzing = false;
      });
      return;
    }

    if (result.voiceParametersScore != null) {
      await storeVoiceParametersScore(result.voiceParametersScore!);
    }
    setState(() {
      voiceAnalysisResult = result;
      isAnalyzing = false;
    });
  }
}
