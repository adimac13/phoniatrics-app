import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/classifiers/helpers.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';

class CNNModel extends VoiceClassifier {
  String modelPath = 'assets/ai_models/audio_cnn.onnx';
  late final OnnxRuntime ort;
  OrtSession? session;
  static const double threshold = 0.5;

  @override
  Future<void> onLoadClassifier() async {
    try {
      ort = OnnxRuntime();
      session = await ort.createSessionFromAsset(modelPath);
    } catch (e) {
      debugPrint('Error initializing AI model: $e');
    }
  }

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
      final Float32List softmaxOutput = calculateSoftmax([logits][0][0]);

      return VoiceAnalysisResult(
        isHealthy: isHealthy([softmaxOutput]),
        confidence: confidence([softmaxOutput]),
        subjectiveScore: subjectiveScore([softmaxOutput]),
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

  @override
  Future<void> onDispose() async {
    try {
      await session!.close();
    } catch (e) {
      debugPrint('Error disposing CNNModel: $e');
    }
  }

  bool isHealthy(List<Object?> args) {
    final Float32List softmaxOutput = args[0] as Float32List;
    return softmaxOutput[1] < threshold;
  }

  double confidence(List<Object?> args) {
    final Float32List softmaxOutput = args[0] as Float32List;
    return isHealthy(args) ? softmaxOutput[0] : softmaxOutput[1];
  }

  int subjectiveScore(List<Object?> args) {
    final Float32List softmaxOutput = args[0] as Float32List;
    if (softmaxOutput[1] < threshold) {
      return ((threshold - softmaxOutput[1]) / threshold * 100).round();
    } else {
      return ((softmaxOutput[1] - threshold) / (1 - threshold) * 100).round();
    }
  }
}
