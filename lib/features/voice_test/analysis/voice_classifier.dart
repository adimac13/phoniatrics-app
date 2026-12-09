/// Base contract and timing wrapper for voice classification models.
library;

import 'package:flutter/foundation.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';

/// Abstract base class for voice classifiers with timed load and inference hooks.
abstract class VoiceClassifier {
  /// Executes [action], logs elapsed duration for [operation] and rethrows on error.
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


  /// Loads model resources via [onLoadClassifier] while measuring load duration.
  Future<void> loadClassifier() async {
    await _measure('loadClassifier', () async {
      await onLoadClassifier();
    });
  }

  /// Runs classification on [recordingPath] via [onRun] while measuring inference time.
  Future<VoiceAnalysisResult?> run(String recordingPath) async {
    return await _measure('inference', () async {
      return await onRun(recordingPath);
    });
  }

  /// Releases model resources via [onDispose].
  Future<void> dispose() async {
    await onDispose();
  }  

  /// Subclass hook to initialize model weights or runtime sessions.
  @protected
  Future<void> onLoadClassifier();

  /// Subclass hook to analyze the audio file at [recordingPath].
  @protected
  Future<VoiceAnalysisResult?> onRun(String recordingPath);

  /// Subclass hook to release allocated resources when the classifier is disposed.
  @protected
  Future<void> onDispose() async {}
}
