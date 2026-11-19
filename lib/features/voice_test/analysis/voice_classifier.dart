import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';

abstract class VoiceClassifier {
  Future<void> init() async {
    await loadClassifier();
  }

  Future<void> loadClassifier();
  Future<VoiceAnalysisResult?> run(String recordingPath);
  bool isHealthy(List<Object?> args);
  double confidence(List<Object?> args);
  double subjectiveScore(List<Object?> args);
}