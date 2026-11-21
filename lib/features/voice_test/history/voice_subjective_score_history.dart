import 'package:shared_preferences/shared_preferences.dart';

const String _voiceSubjectiveScoresKey = 'voice_subjective_scores';

Future<void> storeVoiceSubjectiveScore(int subjectiveScore) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final targetDate = DateTime.now();
  final dateKey =
      '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';
  final newEntry = '$dateKey||$subjectiveScore';

  List<String> entries = prefs.getStringList(_voiceSubjectiveScoresKey) ?? [];

  entries = entries.where((entry) => !entry.startsWith('$dateKey||')).toList();
  entries.add(newEntry);

  await prefs.setStringList(_voiceSubjectiveScoresKey, entries);
}

Future<Map<DateTime, int>> loadVoiceSubjectiveScore() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final List<String>? entries = prefs.getStringList(_voiceSubjectiveScoresKey);

  if (entries == null || entries.isEmpty) {
    return {};
  }

  final Map<DateTime, int> scores = {};

  for (final entry in entries) {
    final parts = entry.split('||');
    if (parts.length == 2) {
      final date = DateTime.tryParse(parts[0]);
      final score = int.tryParse(parts[1]);
      if (date != null && score != null) {
        final normalizedDate = DateTime.utc(date.year, date.month, date.day);
        scores[normalizedDate] = score;
      }
    }
  }

  return scores;
}

Future<void> clearVoiceSubjectiveScores() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.remove(_voiceSubjectiveScoresKey);
}