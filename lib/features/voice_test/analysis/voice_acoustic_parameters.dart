import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';

List<VoiceAcousticParameter> voiceAcousticParameters = [
  VoiceAcousticParameter(namePL: "Jitter", nameENG: "Jitter", min: 0, max: 3, refMin: 0, refMax: 1.04),
  VoiceAcousticParameter(namePL: "Shimmer", nameENG: "Shimmer", min: 0, max: 4, refMin: 0, refMax: 3.81),
  VoiceAcousticParameter(namePL: "HNR", nameENG: "HNR", min: 0, max: 30, refMin: 15, refMax: 30),
];

Map <String, VoiceAcousticParameter> voiceAcousticParametersMap = {
  for (var param in voiceAcousticParameters) param.nameENG: param,
};