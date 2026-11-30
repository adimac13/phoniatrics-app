import 'package:flutter/widgets.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';
import 'package:phoniatrics_app/glos_ffi.dart';

class PraatModel extends VoiceClassifier {
  final BuildContext context;

  PraatModel({required this.context});

  int calculateSubjectiveScore({
    required Map<VoiceAcousticParameter, double> acousticParameters,
  }) {
    final weights = SettingsScope.of(context).subjectiveScoreWeights;

    if (acousticParameters.isEmpty) return 0;

    double weightedSum = 0;
    int totalWeight = 0;

    // for (int i = 0; i < voiceAcousticParameters.length; i++) {
    //   final param = voiceAcousticParameters[i];
    //   final value = acousticParameters[param];
    //   if (value == null) continue;

    //   final weight = i < weights.length ? weights[i] : 1;
    //   final range = param.max - param.min;


    //   final bool higherIsBetter = param.refMax >= param.max;
    //   final double normalized = higherIsBetter
    //       ? (value - param.min) / range
    //       : (param.max - value) / range;
    //   final double paramScore = normalized.clamp(0.0, 1.0) * 100.0;

    //   weightedSum += paramScore * weight;
    //   totalWeight += weight;
    // }

    if (totalWeight <= 0) return 0;
    return (weightedSum / totalWeight).round().clamp(0, 100);
  }

  @override
  Future<void> onLoadClassifier() async {
    return;
  }

  @override
  Future<VoiceAnalysisResult?> onRun(String recordingPath) async {
    // final acousticParameters = {
    //   voiceAcousticParametersMap["Jitter"]!: 1.0,
    //   voiceAcousticParametersMap["Shimmer"]!: 2.0,
    //   voiceAcousticParametersMap["HNR"]!: 20.0,
    // };
    final Map<VoiceAcousticParameter, double> acousticParameters = {};
    try {
      final result = await GlosFfi.analizujPlik(recordingPath);
      final extracted = GlosFfi.extractFeatures(result);
      if (extracted != null) {
        for (final entry in extracted.entries) {
          final value = entry.value;
          final normalName = praatToNormal[entry.key];
          final param = normalName != null
              ? voiceAcousticParametersMap[normalName]
              : null;
          if (param != null && value != null && value.isFinite) {
            acousticParameters[param] = value;
          }
        }
      }
      debugPrint(
        '[PraatModel] Extracted features (${acousticParameters.length}): $extracted',
      );
    } catch (e) {
      debugPrint('[PraatModel] Native feature extraction unavailable: $e');
    }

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
