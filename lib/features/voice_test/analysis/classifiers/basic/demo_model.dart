// This file should not be deleted as it is used in tests.

import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';

class DemoModel extends VoiceClassifier {
  @override
  Future<void> onLoadClassifier() async {
    return;
  }

  @override
  Future<VoiceAnalysisResult?> onRun(String recordingPath) async {
    return VoiceAnalysisResult(
      isHealthy: true,
      confidence: 1.0,
      subjectiveScore: 88,
      acousticParameters: {
        voiceAcousticParametersMap["Jitter"]!: 1.0,
        voiceAcousticParametersMap["Shimmer"]!: 2.0,
        voiceAcousticParametersMap["HNR"]!: 20.0,
      },
    );
  }

  @override
  Future<void> onDispose() async {                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
    return;
  }
}
