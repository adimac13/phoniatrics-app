import 'package:flutter/foundation.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';

abstract class VoiceClassifier {
  Future<T> _measure<T>(String operation, Future<T> Function() action) async {
    final sw = Stopwatch()..start();
    try {
      final result = await action();
      sw.stop();
      debugPrint('[$runtimeType] $operation took: ${sw.elapsedMilliseconds} ms');
      return result;
    } catch (e) {
      sw.stop();
      debugPrint('[$runtimeType] $operation failed after ${sw.elapsedMilliseconds} ms: $e');
      rethrow;
    }
  }


  Future<void> loadClassifier() async {
    await _measure('loadClassifier', () async {
      await onLoadClassifier();
    });
  }

  Future<VoiceAnalysisResult?> run(String recordingPath) async {
    return await _measure('inference', () async {
      return await onRun(recordingPath);
    });
  }

  Future<void> dispose() async {
    await onDispose();
  }  

  @protected
  Future<void> onLoadClassifier();

  @protected
  Future<VoiceAnalysisResult?> onRun(String recordingPath);

  @protected
  Future<void> onDispose() async {}
}
