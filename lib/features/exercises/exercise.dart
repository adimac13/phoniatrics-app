/// Data model representing a single exercise.
library;

/// A voice exercise with titles, subtitles, instructions and duration.
class Exercise {
  final int id;
  final String titlePL;
  final String titleENG;
  final String subtitlePL;
  final String subtitleENG;
  final String instructionPL;
  final String instructionENG;
  final String time;
  final bool requiresLanguage;

  /// Creates an [Exercise] with text, [time] label and optional [requiresLanguage] flag.
  const Exercise({
    required this.id,
    required this.titlePL,
    required this.titleENG,
    required this.subtitlePL,
    required this.subtitleENG,
    required this.instructionPL,
    required this.instructionENG,
    required this.time,
    this.requiresLanguage = false,
  });

  /// Returns the step-by-step instructions in Polish when [isPolish] is true or English otherwise.
  String instruction(bool isPolish) =>
      isPolish ? instructionPL : instructionENG;
}
