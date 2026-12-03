import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:phoniatrics_app/features/voice_test/analysis/classifiers/advanced/cnn_model.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/classifiers/basic/praat_model.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/spectrogram_image.dart';
import 'package:phoniatrics_app/features/voice_test/history/voice_subjective_score_history.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_analysis_report.dart';
import 'package:phoniatrics_app/features/voice_test/instructions/voice_instructions_view.dart';
import 'package:phoniatrics_app/glos_ffi.dart';

class VoiceAnalysisView extends StatefulWidget {
  final String? recordingPath;
  const VoiceAnalysisView({super.key, this.recordingPath});

  @override
  State<VoiceAnalysisView> createState() => _VoiceAnalysisViewState();
}

class _VoiceAnalysisViewState extends State<VoiceAnalysisView> {
  final PlayerController playerController = PlayerController();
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

  Future<Map<String, dynamic>?> _checkRecording() async {
    final stopwatch = Stopwatch()..start();
    final path = widget.recordingPath;
    if (path == null || path.isEmpty) return null;
    try {
      // Wait briefly if the WAV file is still being finalized right after stop().
      final file = File(path);
      for (int i = 0; i < 6; i++) {
        if (await file.exists() && await file.length() > 44) break;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }

      final check = await GlosFfi.sprawdzNagranie(path);
      final totalDurationS = (check['czas_s'] as num?)?.toDouble() ?? 0.0;
      final fsHz = (check['fs_hz'] as num?)?.toDouble() ?? 0.0;
      final vowelDurationS = (check['czas_samogloski_s'] as num?)?.toDouble() ?? 0.0;
      final tooShort = check['za_krotkie'] == true || vowelDurationS < 3.0;
      final confidenceOk = check['pewnosc_ok'] == true;
      final snrDb = (check['snr_db'] as num?)?.toDouble();
      final clipFraction = (check['przesterowanie_frakcja'] as num?)?.toDouble() ?? 0.0;
      final clipped = clipFraction > 0.001;

      debugPrint(
        '[VoiceAnalysisView] sprawdzNagranie: '
        'fs_hz=$fsHz, czas_s=$totalDurationS, '
        'czas_samogloski_s=$vowelDurationS (za_krotkie=$tooShort), '
        'pewnosc_ok=$confidenceOk, snr_db=$snrDb, clipped=$clipped ($clipFraction), '
        'wariant=${check['wariant']}, ostrzezenia=${check['ostrzezenia']}',
      );

      if (mounted) {
        setState(() {
          recordingCheckResult = check;
        });

        final reasonsPL = <String>[];
        final reasonsENG = <String>[];
        if (check.containsKey('blad')) {
          reasonsPL.add('Nie udało się odczytać nagrania.');
          reasonsENG.add('Could not read the recording.');
        } else if (vowelDurationS <= 0.0) {
          reasonsPL.add('Nie wykryto podtrzymanej fonacji głosu.');
          reasonsENG.add('No sustained voice phonation was detected.');
        } else {
          if (tooShort) {
            reasonsPL.add(
              'Samogłoska trwa zbyt krótko (${vowelDurationS.toStringAsFixed(1)} s — wymagane min. 3 s).',
            );
            reasonsENG.add(
              'The vowel is too short (${vowelDurationS.toStringAsFixed(1)} s — at least 3 s required).',
            );
          }
          if (!confidenceOk) {
            reasonsPL.add('Nie udało się pewnie rozpoznać samogłoski.');
            reasonsENG.add('Could not reliably recognize the vowel.');
          }
          if (clipped) {
            reasonsPL.add('Nagranie jest przesterowane (zbyt głośne).');
            reasonsENG.add('The recording is clipped (too loud).');
          }
        }

        if (reasonsPL.isNotEmpty) {
          _showInvalidRecordingDialog(reasonsPL, reasonsENG);
        } else {
          setState(() {
            isRecordingValid = true;
          });
        }
      }
      return check;
    } catch (e) {
      debugPrint('[VoiceAnalysisView] sprawdzNagranie unavailable: $e');
      return null;
    } finally {
      stopwatch.stop();
      debugPrint(
        '[VoiceAnalysisView] _checkRecording took ${stopwatch.elapsedMilliseconds} ms',
      );
    }
  }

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

  Future<void> _initPlayer() async {
    await playerController.preparePlayer(
      path: widget.recordingPath!,
      shouldExtractWaveform: false,
    );
    await playerController.setFinishMode(finishMode: FinishMode.pause);
    if (mounted) {
      setState(() {
        isPlayerReady = true;
      });
    }
  }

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

  Future<void> _initClassifier() async {
    advancedClassifier = CNNModel();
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

  @override
  void initState() {
    super.initState();
    _recordingCheckFuture = _checkRecording();
    _initPlayer();
    _initClassifier();
    _initSpectrogram();
  }

  @override
  void dispose() {
    playerController.dispose();
    advancedClassifier.dispose();
    basicClassifier.dispose();
    deleteRecording();
    super.dispose();
  }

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
                          if (mounted && isPlayerReady) {
                            await playerController.startPlayer();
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

  Future<void> performAdvancedAnalysis() async {
    VoiceAnalysisResult concatenateResults(
      VoiceAnalysisResult basic,
      VoiceAnalysisResult advanced,
    ) {
      return VoiceAnalysisResult(
        isHealthy: advanced.isHealthy,
        confidence: advanced.confidence,
        subjectiveScore: basic.subjectiveScore,
        acousticParameters: basic.acousticParameters,
      );
    }

    if (widget.recordingPath == null || widget.recordingPath!.isEmpty) {
      setState(() {
        isAnalyzing = false;
      });
      return;
    }

    await _recordingCheckFuture;

    // TODO: remove temporary test asset
    // final testAssetData = await rootBundle.load('assets/wav_files_test/2281-a_n_16k.wav');
    // final testWavFile = File('${Directory.systemTemp.path}/1234-a_n_16k.wav');
    // await testWavFile.writeAsBytes(testAssetData.buffer.asUint8List(), flush: true);
    // final testPath = testWavFile.path;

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
    if (finalResult.subjectiveScore != null) {
      await storeVoiceSubjectiveScore(finalResult.subjectiveScore!);
    }
    setState(() {
      voiceAnalysisResult = finalResult;
      isAnalyzing = false;
    });
  }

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

    if (result.subjectiveScore != null) {
      await storeVoiceSubjectiveScore(result.subjectiveScore!);
    }
    setState(() {
      voiceAnalysisResult = result;
      isAnalyzing = false;
    });
  }
}
