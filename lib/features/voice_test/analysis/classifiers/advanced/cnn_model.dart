/// ONNX-based 1D CNN voice classifier with dual-threshold uncertainty gating.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/classifiers/helpers.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';

/// Runs an ONNX CNN model on raw voice waveforms to predict vocal health.
class CNNModel extends VoiceClassifier {
  String modelPath = 'assets/ai_models/cnn_fold0.onnx';
  late final OnnxRuntime ort;
  OrtSession? session;
  static const double lowThreshold = 0.3505;
  static const double highThreshold = 0.6350;
  final Map<String, dynamic>? Function()? getRecordingCheck;

  /// Creates a CNN classifier with an optional [getRecordingCheck] callback
  /// supplying recording quality metrics for confidence weighting.
  CNNModel({this.getRecordingCheck});

  /// Initializes the ONNX Runtime and loads the bundled CNN model asset.
  @override
  Future<void> onLoadClassifier() async {
    try {
      ort = OnnxRuntime();
      session = await ort.createSessionFromAsset(modelPath);
    } catch (e) {
      debugPrint('Error initializing AI model: $e');
    }
  }

  /// Runs CNN inference on the WAV file at [recordingPath] and returns a
  /// [VoiceAnalysisResult] or `null` if the session is unloaded or fails.
  @override
  Future<VoiceAnalysisResult?> onRun(String recordingPath) async {
    if (session == null) {
      debugPrint('Error: ONNX session is not loaded.');
      return null;
    }

    final Float32List floatList = await wavFileToFloat32(recordingPath);

    final inputTensor = await OrtValue.fromList(floatList, [
      1,
      floatList.length,
    ]);

    Map<String, OrtValue>? outputs;

    try {
      outputs = await session!.run({'waveform': inputTensor});
      final outputTensor = outputs['logits'];

      if (outputTensor == null) {
        throw const FormatException('Output tensor is null.');
      }
      final logits = await outputTensor.asList();
      debugPrint("RAW LOGITS: $logits");
      final Float32List softmaxOutput = calculateSoftmax([logits][0][0]);

      return VoiceAnalysisResult(
        isHealthy: isHealthy([softmaxOutput]),
        confidence: confidence([softmaxOutput]),
        voiceParametersScore: null,
        acousticParameters: null,
      );
    } catch (e) {
      debugPrint('Error running AI model: $e');
      return null;
    } finally {
      await inputTensor.dispose();
      if (outputs != null) {
        for (final tensor in outputs.values) {
          await tensor.dispose();
        }
      }
    }
  }

  /// Closes the active ONNX Runtime session.
  @override
  Future<void> onDispose() async {
    try {
      await session!.close();
    } catch (e) {
      debugPrint('Error disposing CNNModel: $e');
    }
  }

  /// Classifies the softmax probabilities in [args] as healthy (`true`),
  /// pathological (`false`) or inconclusive (`null`) between thresholds.
  bool? isHealthy(List<Object?> args) {
    final Float32List softmaxOutput = args[0] as Float32List;
    final p = softmaxOutput[1];
    if (p < lowThreshold) return true;
    if (p > highThreshold) return false;
    return null;
  }

  /// Computes a `[0.0, 1.0]` confidence score from threshold margin in [args]
  /// blended with recording audio quality or `null` when inconclusive.
  double? confidence(List<Object?> args) {
    final Float32List softmaxOutput = args[0] as Float32List;
    final p = softmaxOutput[1];
    final healthy = isHealthy(args);
    if (healthy == null) return null;
    final normalizedDistance = healthy
        ? ((lowThreshold - p) / lowThreshold).clamp(0.0, 1.0)
        : ((p - highThreshold) / (1.0 - highThreshold)).clamp(0.0, 1.0);
    final paramConfidence = 0.5 + 0.5 * normalizedDistance;
    final audioQuality = calculateAudioQuality(getRecordingCheck?.call());
    return (0.75 * paramConfidence + 0.25 * audioQuality).clamp(0.0, 1.0);
  }
}
