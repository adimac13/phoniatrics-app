class VoiceAnalysisResult{
  final bool? isHealthy;
  final double? confidence;
  final double? subjectiveScore;

  VoiceAnalysisResult({
    required this.isHealthy,
    required this.confidence,
    required this.subjectiveScore,
  });
}