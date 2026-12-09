/// Stub voice classifier returning deterministic results for tests.
library;

// This file should not be deleted as it is used in tests.

import 'package:flutter/widgets.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';

/// Mock [VoiceClassifier] that returns fixed acoustic values and healthy verdict.
class DemoModel extends VoiceClassifier {
  final BuildContext context;

  /// Creates a [DemoModel] using [context] to read voice parameters score weights.
  DemoModel({required this.context});

  /// Computes a weighted `0`–`100` voice parameters score from [acousticParameters]
  /// using the user-configured weights in [SettingsScope].
  int calculateVoiceParametersScore({
    required Map<VoiceAcousticParameter, double> acousticParameters,
  }) {
    final weights = SettingsScope.of(context).voiceParametersScoreWeights;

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

  /// No-op loader since [DemoModel] uses hardcoded values.
  @override
  Future<void> onLoadClassifier() async {
    return;
  }

  /// Returns a fixed healthy [VoiceAnalysisResult] with sample acoustic values
  /// regardless of [recordingPath].
  @override
  Future<VoiceAnalysisResult?> onRun(String recordingPath) async {
    final acousticParameters = {
      voiceAcousticParametersMap["Jitter [%]"]!: 1.0,
      voiceAcousticParametersMap["Shimmer [%]"]!: 2.0,
      voiceAcousticParametersMap["HNR [dB]"]!: 20.0,
    };
    final voiceParametersScore = calculateVoiceParametersScore(
      acousticParameters: acousticParameters,
    );

    return VoiceAnalysisResult(
      isHealthy: true,
      confidence: 0.98,
      voiceParametersScore: voiceParametersScore,
      acousticParameters: acousticParameters,
    );
  }

  /// No-op disposal hook for [DemoModel].
  @override
  Future<void> onDispose() async {                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
    return;
  }
}
