class VoiceAcousticParameter {
  final String namePL;
  final String nameENG;
  final double? min;
  final double? max;
  final double? refMin;
  final double? refMax;

  VoiceAcousticParameter({
    required this.namePL,
    required this.nameENG,
    this.min,
    this.max,
    this.refMin,
    this.refMax,
  });
}
