/// Model describing a voice acoustic parameter and its reference bounds.
library;

/// Metadata and optional value/reference ranges for a voice acoustic parameter.
class VoiceAcousticParameter {
  final String namePL;
  final String nameENG;
  final double? min;
  final double? max;
  final double? refMin;
  final double? refMax;

  /// Creates a parameter with Polish ([namePL]) and English ([nameENG]) labels
  /// and optional scale ([min], [max]) and norm ([refMin], [refMax]) bounds.
  VoiceAcousticParameter({
    required this.namePL,
    required this.nameENG,
    this.min,
    this.max,
    this.refMin,
    this.refMax,
  });
}
