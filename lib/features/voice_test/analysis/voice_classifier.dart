import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';

abstract class VoiceClassifier {
  Future<void> init() async {
    await loadClassifier();
  }

  Future<void> loadClassifier();
  Future<VoiceAnalysisResult?> run(String recordingPath);
}