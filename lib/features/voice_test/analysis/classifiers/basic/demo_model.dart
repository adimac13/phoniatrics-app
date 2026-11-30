// This file should not be deleted as it is used in tests.

import 'package:flutter/widgets.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';

class DemoModel extends VoiceClassifier {
  final BuildContext context;

  DemoModel({required this.context});

  int calculateSubjectiveScore({
    required Map<VoiceAcousticParameter, double> acousticParameters,
  }) {
    final weights = SettingsScope.of(context).subjectiveScoreWeights;

    if (acousticParameters.isEmpty) return 0;

    double weightedSum = 0;
    int totalWeight = 0;

    for (int i = 0; i < voiceAcousticParameters.length; i++) {
      final param = voiceAcousticParameters[i];
      final value = acousticParameters[param];
      final min = param.min;
      final max = param.max;
      final refMax = param.refMax;
      if (value == null || min == null || max == null || refMax == null || max <= min) {
        continue;
      }

      final weight = i < weights.length ? weights[i] : 1;
      final range = max - min;

      final bool higherIsBetter = refMax >= max;
      final double normalized = higherIsBetter
          ? (value - min) / range
          : (max - value) / range;
      final double paramScore = normalized.clamp(0.0, 1.0) * 100.0;

      weightedSum += paramScore * weight;
      totalWeight += weight;
    }

    if (totalWeight <= 0) return 0;
    return (weightedSum / totalWeight).round().clamp(0, 100);
  }

  @override
  Future<void> onLoadClassifier() async {
    return;
  }

  @override
  Future<VoiceAnalysisResult?> onRun(String recordingPath) async {
    final acousticParameters = {
      voiceAcousticParametersMap["Jitter [%]"]!: 1.0,
      voiceAcousticParametersMap["Shimmer [%]"]!: 2.0,
      voiceAcousticParametersMap["HNR [dB]"]!: 20.0,
    };
    final subjectiveScore = calculateSubjectiveScore(
      acousticParameters: acousticParameters,
    );

    return VoiceAnalysisResult(
      isHealthy: true,
      confidence: 0.98,
      subjectiveScore: subjectiveScore,
      acousticParameters: acousticParameters,
    );
  }

  @override
  Future<void> onDispose() async {                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
    return;
  }
}
