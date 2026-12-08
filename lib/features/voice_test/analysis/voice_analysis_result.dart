import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';

class VoiceAnalysisResult{
  final bool? isHealthy;
  final double? confidence;
  final int? subjectiveScore;
  final Map<VoiceAcousticParameter, double>? acousticParameters;
  final bool? basicIsHealthy;
  final bool? advancedIsHealthy;

  VoiceAnalysisResult({
    required this.isHealthy,
    required this.confidence,
    required this.subjectiveScore,
    required this.acousticParameters,
    this.basicIsHealthy,
    this.advancedIsHealthy,
  });
}