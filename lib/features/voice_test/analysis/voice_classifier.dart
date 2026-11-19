import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/voice_capture_config.dart';

// TODO create one TOP class AIModel, all the AI models should inherit from this class

class VoiceClassifier {
  String modelPath = 'assets/ai_models/audio_cnn.onnx';
  late final OnnxRuntime ort;
  late final OrtSession session;
  static const double threshold = 0.5;

  Future<void> init() async {
    try {
      ort = OnnxRuntime();
      session = await ort.createSessionFromAsset(modelPath);
    } catch (e) {
      debugPrint('Error initializing AI model: $e');
    }
  }

  Future<VoiceAnalysisResult?> run(String recordingPath) async {
    final Float32List floatList = await _wavFileToFloat32(recordingPath);

    final inputTensor = await OrtValue.fromList(floatList, [
      1,
      floatList.length,
    ]);

    Map<String, OrtValue>? outputs;

    try {
      outputs = await session.run({'waveform': inputTensor});
      final outputTensor = outputs['logits'];

      if (outputTensor == null) {
        throw const FormatException('Output tensor is null.');
      }

      final logits = await outputTensor.asList();
      final softmaxOutput = calculateSoftmax(logits);

      return VoiceAnalysisResult(
        isHealthy: isHealthy(softmaxOutput),
        confidence: isHealthy(softmaxOutput)
            ? softmaxOutput[0]
            : softmaxOutput[1],
        subjectiveScore: subjectiveScore(softmaxOutput),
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

  Future<Float32List> _wavFileToFloat32(String recordingPath) async {
    Uint8List rawRecording = await File(recordingPath).readAsBytes();
    int dataOffset = -1;
    for (int i = 0; i < rawRecording.length - 8; i++) {
      if (rawRecording[i] == 0x64 &&
          rawRecording[i + 1] == 0x61 &&
          rawRecording[i + 2] == 0x74 &&
          rawRecording[i + 3] == 0x61) {
        dataOffset = i + 8;
        break;
      }
    }

    if (dataOffset == -1 || dataOffset >= rawRecording.length) {
      throw const FormatException('Missing "data" section.');
    }

    int byteLength = rawRecording.length - dataOffset;
    byteLength ~/= 2;
    if (byteLength <= 0) {
      throw const FormatException('No PCM data found.');
    }

    if (byteLength > maxSamples) {
      byteLength = maxSamples;
    }

    final byteData = ByteData.sublistView(rawRecording, dataOffset);
    final floatList = Float32List(byteLength);

    // double maxAmplitude = 0.0;

    for (int i = 0; i < byteLength; i++) {
      final int int16Sample = byteData.getInt16(i * 2, Endian.little);
      final double normalized = int16Sample / 32768.0;
      if (!normalized.isFinite) {
        throw const FormatException('Invalid sample (NaN/Infinity).');
      }
      // final double absVal = normalized.abs();
      // if (absVal > maxAmplitude) {
      //   maxAmplitude = absVal;
      // }
      floatList[i] = normalized;
    }
    return floatList;
  }

  Float32List calculateSoftmax(List logits) {
    final floatList = Float32List(logits[0].length);
    double sumExp = 0.0;
    for (int i = 0; i < logits[0].length; i++) {
      floatList[i] = math.exp(logits[0][i]);
      sumExp += floatList[i];
    }
    for (int i = 0; i < floatList.length; i++) {
      floatList[i] /= sumExp;
    }
    return floatList;
  }

  bool isHealthy(Float32List softmaxOutput) {
    return softmaxOutput[1] < threshold;
  }

  double subjectiveScore(Float32List softmaxOutput) {
    if (softmaxOutput[1] < threshold) {
      return ((threshold - softmaxOutput[1]) / threshold * 100);
    } else {
      return ((softmaxOutput[1] - threshold) / (1 - threshold) * 100);
    }
  }
}
