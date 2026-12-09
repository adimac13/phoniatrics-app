/// Result data model returned by voice classifiers.
library;

import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';

/// Output of a voice classification run, including health verdict,
/// confidence score, voice parameters score and extracted acoustic parameters.
class VoiceAnalysisResult{
  final bool? isHealthy;
  final double? confidence;
  final int? voiceParametersScore;
  final Map<VoiceAcousticParameter, double>? acousticParameters;
  final bool? basicIsHealthy;
  final bool? advancedIsHealthy;

  /// Creates a voice analysis result with the given classification fields
  /// and optional [basicIsHealthy] and [advancedIsHealthy] sub-verdicts.
  VoiceAnalysisResult({
    required this.isHealthy,
    required this.confidence,
    required this.voiceParametersScore,
    required this.acousticParameters,
    this.basicIsHealthy,
    this.advancedIsHealthy,
  });
}