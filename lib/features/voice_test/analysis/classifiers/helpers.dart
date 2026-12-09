/// Audio preprocessing, softmax and recording-quality helpers for classifiers.
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:phoniatrics_app/features/voice_test/voice_capture_config.dart';

/// Reads a 16-bit PCM WAV file at [recordingPath] and returns up to
/// [maxSamples] samples normalized to `[-1.0, 1.0]`.
Future<Float32List> wavFileToFloat32(String recordingPath) async {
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
    throw const FormatException('No data found.');
  }

  if (byteLength > maxSamples) {
    byteLength = maxSamples;
  }

  final byteData = ByteData.sublistView(rawRecording, dataOffset);
  final floatList = Float32List(byteLength);

  for (int i = 0; i < byteLength; i++) {
    final int int16Sample = byteData.getInt16(i * 2, Endian.little);
    final double normalized = int16Sample / 32768.0;
    if (!normalized.isFinite) {
      throw const FormatException('Invalid sample (NaN/Infinity).');
    }

    floatList[i] = normalized;
  }
  return floatList;
}

/// Computes the softmax probability distribution for raw model [logits].
Float32List calculateSoftmax(List logits) {
  final floatList = Float32List(logits.length);
  double sumExp = 0.0;
  for (int i = 0; i < logits.length; i++) {
    floatList[i] = math.exp(logits[i]);
    sumExp += floatList[i];
  }
  for (int i = 0; i < floatList.length; i++) {
    floatList[i] /= sumExp;
  }
  return floatList;
}

/// Scores recording quality in `[0.0, 1.0]` from [check] metrics (SNR, vowel
/// duration, vowel confidence and clipping), returning `0.5` if [check] is null.
double calculateAudioQuality(Map<String, dynamic>? check) {
  if (check == null) return 0.5;
  final snr = (check['snr_db'] as num?)?.toDouble() ?? 0.0;
  final dur = (check['czas_samogloski_s'] as num?)?.toDouble() ?? 0.0;
  final vowelConf = (check['pewnosc_przypisania'] as num?)?.toDouble() ?? 0.0;
  final clip = (check['przesterowanie_frakcja'] as num?)?.toDouble() ?? 0.0;

  final snrScore = ((snr - 10.0) / 15.0).clamp(0.0, 1.0);
  final durScore = (dur / 1.0).clamp(0.0, 1.0);
  final vowelScore = vowelConf.clamp(0.0, 1.0);
  final clipScore = clip <= 0.001 ? 1.0 : 0.0;

  return (snrScore + durScore + vowelScore + clipScore) / 4.0;
}
