class Exercise {
  final int id;
  final String titlePL;
  final String titleENG;
  final String subtitlePL;
  final String subtitleENG;
  final String instructionPL;
  final String instructionENG;
  final String time;
  final String video;

  const Exercise({
    required this.id,
    required this.titlePL,
    required this.titleENG,
    required this.subtitlePL,
    required this.subtitleENG,
    required this.instructionPL,
    required this.instructionENG,
    required this.time,
    required this.video
  });

  String title(bool isPolish) => isPolish ? titlePL : titleENG;
  String subtitle(bool isPolish) => isPolish ? subtitlePL : subtitleENG;
  String instruction(bool isPolish) =>
      isPolish ? instructionPL : instructionENG;
}