import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/classifiers/helpers.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_classifier.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/glos_ffi.dart';

class PraatModel extends VoiceClassifier {
  final BuildContext context;
  final Map<String, dynamic>? Function()? getRecordingCheck;

  PraatModel({required this.context, this.getRecordingCheck});

  static Future<({
    Map<String, dynamic> check,
    List<String> reasonsPL,
    List<String> reasonsENG,
  })?> checkRecording(String? path) async {
    final stopwatch = Stopwatch()..start();
    if (path == null || path.isEmpty) return null;
    try {
      // Wait briefly if the WAV file is still being finalized right after stop().
      final file = File(path);
      for (int i = 0; i < 6; i++) {
        if (await file.exists() && await file.length() > 44) break;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }

      final check = await GlosFfi.checkRecording(path);
      final totalDurationS = (check['czas_s'] as num?)?.toDouble() ?? 0.0;
      final fsHz = (check['fs_hz'] as num?)?.toDouble() ?? 0.0;
      final vowelDurationS =
          (check['czas_samogloski_s'] as num?)?.toDouble() ?? 0.0;
      final tooShort = check['za_krotkie'] == true || vowelDurationS < 1.0;
      final detectedA = check['wykryto_a'] == true;
      final snrDb = (check['snr_db'] as num?)?.toDouble();
      final clipFraction =
          (check['przesterowanie_frakcja'] as num?)?.toDouble() ?? 0.0;
      final clipped = clipFraction > 0.001;

      debugPrint(
        '[PraatModel] checkRecording: '
        'fs_hz=$fsHz, czas_s=$totalDurationS, '
        'czas_samogloski_s=$vowelDurationS (za_krotkie=$tooShort), '
        'wykryto_a=$detectedA, snr_db=$snrDb, clipped=$clipped ($clipFraction), '
        'ostrzezenia=${check['ostrzezenia']}',
      );

      final reasonsPL = <String>[];
      final reasonsENG = <String>[];
      if (check.containsKey('blad')) {
        reasonsPL.add('Nie udało się odczytać nagrania.');
        reasonsENG.add('Could not read the recording.');
      } else if (vowelDurationS <= 0.0) {
        reasonsPL.add('Nie wykryto podtrzymanej fonacji głosu.');
        reasonsENG.add('No sustained voice phonation was detected.');
      } else {
        if (tooShort) {
          reasonsPL.add(
            'Samogłoska trwa zbyt krótko (${vowelDurationS.toStringAsFixed(1)} s — wymagane min. 1 s).',
          );
          reasonsENG.add(
            'The vowel is too short (${vowelDurationS.toStringAsFixed(1)} s — at least 1 s required).',
          );
        }
        if (!detectedA) {
          reasonsPL.add('Nie wykryto samogłoski /a/.');
          reasonsENG.add('Vowel /a/ was not detected.');
        }
        if (clipped) {
          reasonsPL.add('Nagranie jest przesterowane (zbyt głośne).');
          reasonsENG.add('The recording is clipped (too loud).');
        }
      }

      return (check: check, reasonsPL: reasonsPL, reasonsENG: reasonsENG);
    } catch (e) {
      debugPrint('[PraatModel] checkRecording unavailable: $e');
      return null;
    } finally {
      stopwatch.stop();
      debugPrint(
        '[PraatModel] checkRecording took ${stopwatch.elapsedMilliseconds} ms',
      );
    }
  }

  bool? _detectIsHealthy(Map<VoiceAcousticParameter, double> acousticParameters) {
    int inNorm = 0;
    int outOfNorm = 0;

    for (final param in voiceAcousticParameters) {
      final value = acousticParameters[param];
      if (value == null || param.refMin == null || param.refMax == null) {
        continue;
      }
      if (value >= param.refMin! && value <= param.refMax!) {
        inNorm++;
      } else {
        outOfNorm++;
      }
    }

    if (inNorm + outOfNorm == 0 || inNorm == outOfNorm) return null;
    return inNorm > outOfNorm;
  }

  double? _calculateConfidence(
    Map<VoiceAcousticParameter, double> acousticParameters,
    bool? isHealthy,
  ) {
    if (isHealthy == null) return null;

    double paramSum = 0;
    int paramCount = 0;

    for (final param in voiceAcousticParameters) {
      final value = acousticParameters[param];
      final min = param.min;
      final max = param.max;
      final refMin = param.refMin;
      final refMax = param.refMax;
      if (value == null || min == null || max == null || refMin == null || refMax == null) {
        continue;
      }

      double dist = 0.0;
      if (value > refMax && max > refMax) {
        dist = ((value - refMax) / (max - refMax)).clamp(0.0, 1.0);
      } else if (value < refMin && refMin > min) {
        dist = ((refMin - value) / (refMin - min)).clamp(0.0, 1.0);
      }

      final score = isHealthy ? (1.0 - dist) : (dist == 0.0 ? 0.0 : 0.5 + 0.5 * dist);
      paramSum += score;
      paramCount++;
    }

    if (paramCount == 0) return null;
    final paramConfidence = paramSum / paramCount;

    final audioQuality = calculateAudioQuality(getRecordingCheck?.call());

    return (0.75 * paramConfidence + 0.25 * audioQuality).clamp(0.0, 1.0);
  }

  int? calculateSubjectiveScore({
    required Map<VoiceAcousticParameter, double> acousticParameters,
  }) {
    final weights = SettingsScope.of(context).subjectiveScoreWeights;
    if (acousticParameters.isEmpty) return null;

    double weightedSum = 0;
    int totalWeight = 0;

    final parameters = voiceParametersWithReferenceRanges;
    for (int i = 0; i < parameters.length; i++) {
      final param = parameters[i];
      final value = acousticParameters[param];
      final min = param.min;
      final max = param.max;
      final refMax = param.refMax;
      if (value == null || min == null || max == null || refMax == null || max <= min) {
        continue;
      }

      final weight = i < weights.length ? weights[i] : 1;
      final range = max - min;
      final higherIsBetter = refMax >= max;
      final normalized = higherIsBetter
          ? (value - min) / range
          : (max - value) / range;

      weightedSum += normalized.clamp(0.0, 1.0) * 100.0 * weight;
      totalWeight += weight;
    }

    if (totalWeight <= 0) return null;
    return (weightedSum / totalWeight).round().clamp(0, 100);
  }

  @override
  Future<void> onLoadClassifier() async {
    return;
  }

  @override
  Future<VoiceAnalysisResult?> onRun(String recordingPath) async {
    final Map<VoiceAcousticParameter, double> acousticParameters = {};
    try {
      final result = await GlosFfi.analyzeFile(recordingPath);
      final extracted = GlosFfi.extractFeatures(result);
      if (extracted != null) {
        for (final entry in extracted.entries) {
          final value = entry.value;
          final normalName = praatToNormal[entry.key];
          final param = normalName != null
              ? voiceAcousticParametersMap[normalName]
              : null;
          if (param != null && value != null && value.isFinite) {
            acousticParameters[param] = value;
          }
        }
      }
      debugPrint(
        '[PraatModel] Extracted features (${acousticParameters.length}): $extracted',
      );
    } catch (e) {
      debugPrint('[PraatModel] Native feature extraction unavailable: $e');
    }

    final isHealthy = _detectIsHealthy(acousticParameters);
    final confidence = _calculateConfidence(acousticParameters, isHealthy);
    final subjectiveScore = calculateSubjectiveScore(
      acousticParameters: acousticParameters,
    );

    return VoiceAnalysisResult(
      isHealthy: isHealthy,
      confidence: confidence,
      subjectiveScore: subjectiveScore,
      acousticParameters: acousticParameters.isEmpty ? null : acousticParameters,
    );
  }

  @override
  Future<void> onDispose() async {                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
    return;
  }
}
