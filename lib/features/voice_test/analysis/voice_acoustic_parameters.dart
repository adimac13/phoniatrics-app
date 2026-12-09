/// Catalog of supported voice acoustic parameters and Praat feature mappings.
library;

import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';

/// Ordered list of all acoustic parameters tracked during voice analysis.
List<VoiceAcousticParameter> voiceAcousticParameters = [
  // Parameters with reference ranges
  VoiceAcousticParameter(namePL: "Jitter [%]", nameENG: "Jitter [%]", min: 0, max: 3, refMin: 0, refMax: 1.04),
  VoiceAcousticParameter(namePL: "Jitter bezwzględny [us]", nameENG: "Absolute jitter [us]", min: 0, max: 200, refMin: 0, refMax: 83.2),
  VoiceAcousticParameter(namePL: "Jitter RAP [%]", nameENG: "Jitter RAP [%]", min: 0, max: 2, refMin: 0, refMax: 0.68),
  VoiceAcousticParameter(namePL: "Jitter PPQ5 [%]", nameENG: "Jitter PPQ5 [%]", min: 0, max: 2.5, refMin: 0, refMax: 0.84),
  VoiceAcousticParameter(namePL: "Shimmer [%]", nameENG: "Shimmer [%]", min: 0, max: 10, refMin: 0, refMax: 3.81),
  VoiceAcousticParameter(namePL: "Shimmer [dB]", nameENG: "Shimmer [dB]", min: 0, max: 1.0, refMin: 0, refMax: 0.35),
  VoiceAcousticParameter(namePL: "Shimmer APQ11 [%]", nameENG: "Shimmer APQ11 [%]", min: 0, max: 8, refMin: 0, refMax: 3.07),

  // Prarameters without ranges
  VoiceAcousticParameter(namePL: "CPPS [dB]", nameENG: "CPPS [dB]"),
  VoiceAcousticParameter(namePL: "HNR [dB]", nameENG: "HNR [dB]"),
  VoiceAcousticParameter(namePL: "Średnie F0 [Hz]", nameENG: "Mean F0 [Hz]"),
  VoiceAcousticParameter(namePL: "Minimalne F0 [Hz]", nameENG: "Min F0 [Hz]"),
  VoiceAcousticParameter(namePL: "Maksymalne F0 [Hz]", nameENG: "Max F0 [Hz]"),
  VoiceAcousticParameter(namePL: "Formant F1 [Hz]", nameENG: "Formant F1 [Hz]"),
  VoiceAcousticParameter(namePL: "Formant F2 [Hz]", nameENG: "Formant F2 [Hz]"),
  VoiceAcousticParameter(namePL: "Formant F3 [Hz]", nameENG: "Formant F3 [Hz]"),
  VoiceAcousticParameter(namePL: "Formant F4 [Hz]", nameENG: "Formant F4 [Hz]"),
  VoiceAcousticParameter(namePL: "Szerokość pasma B1 [Hz]", nameENG: "Bandwidth B1 [Hz]"),
  VoiceAcousticParameter(namePL: "Szerokość pasma B2 [Hz]", nameENG: "Bandwidth B2 [Hz]"),
  VoiceAcousticParameter(namePL: "Szerokość pasma B3 [Hz]", nameENG: "Bandwidth B3 [Hz]"),
  VoiceAcousticParameter(namePL: "Szerokość pasma B4 [Hz]", nameENG: "Bandwidth B4 [Hz]"),
  for (int i = 1; i <= 13; i++)
    VoiceAcousticParameter(namePL: "MFCC $i (średnia)", nameENG: "MFCC $i (mean)"),
  for (int i = 1; i <= 13; i++)
    VoiceAcousticParameter(namePL: "MFCC $i (odch. std.)", nameENG: "MFCC $i (std)"),
];

/// Returns the subset of [voiceAcousticParameters] that define both
/// `refMin` and `refMax` norm bounds.
List<VoiceAcousticParameter> get voiceParametersWithReferenceRanges =>
    voiceAcousticParameters
        .where((param) => param.refMin != null && param.refMax != null)
        .toList();

/// Lookup map from English parameter name (`nameENG`) to its definition.
Map<String, VoiceAcousticParameter> voiceAcousticParametersMap = {
  for (var param in voiceAcousticParameters) param.nameENG: param,
};

/// Maps native `glos`/Praat JSON feature keys to English parameter names in
/// [voiceAcousticParametersMap].
Map<String, String> praatToNormal = {
  "jitter_local_%": "Jitter [%]",
  "jitter_local_abs_us": "Absolute jitter [us]",
  "jitter_rap_%": "Jitter RAP [%]",
  "jitter_ppq5_%": "Jitter PPQ5 [%]",
  "shimmer_local_%": "Shimmer [%]",
  "shimmer_local_db": "Shimmer [dB]",
  "shimmer_apq11_%": "Shimmer APQ11 [%]",
  "cpps_db": "CPPS [dB]",
  "hnr_cc_db": "HNR [dB]",
  "f0_srednia_hz": "Mean F0 [Hz]",
  "f0_min_hz": "Min F0 [Hz]",
  "f0_max_hz": "Max F0 [Hz]",
  "F1": "Formant F1 [Hz]",
  "F2": "Formant F2 [Hz]",
  "F3": "Formant F3 [Hz]",
  "F4": "Formant F4 [Hz]",
  "B1": "Bandwidth B1 [Hz]",
  "B2": "Bandwidth B2 [Hz]",
  "B3": "Bandwidth B3 [Hz]",
  "B4": "Bandwidth B4 [Hz]",
  for (int i = 1; i <= 13; i++) "mfcc${i}_mean": "MFCC $i (mean)",
  for (int i = 1; i <= 13; i++) "mfcc${i}_std": "MFCC $i (std)",
};