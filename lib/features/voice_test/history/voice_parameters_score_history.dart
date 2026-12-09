/// Persistent storage helpers for saving, loading and clearing daily
/// voice parameters assessment scores in shared preferences.
library;

import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences key under which daily voice parameters scores are stored.
const String _voiceParametersScoresKey = 'voice_parameters_scores';

/// Saves [voiceParametersScore] for today's date, replacing any earlier entry from
/// the same day.
Future<void> storeVoiceParametersScore(int voiceParametersScore) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final targetDate = DateTime.now();
  final dateKey =
      '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';
  final newEntry = '$dateKey||$voiceParametersScore';

  List<String> entries = prefs.getStringList(_voiceParametersScoresKey) ?? [];

  entries = entries.where((entry) => !entry.startsWith('$dateKey||')).toList();
  entries.add(newEntry);

  await prefs.setStringList(_voiceParametersScoresKey, entries);
}

/// Loads all stored voice parameters scores keyed by UTC midnight date.
Future<Map<DateTime, int>> loadVoiceParametersScore() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final List<String>? entries = prefs.getStringList(_voiceParametersScoresKey);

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

/// Removes all saved voice parameters scores from shared preferences.
Future<void> clearVoiceParametersScores() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.remove(_voiceParametersScoresKey);
}