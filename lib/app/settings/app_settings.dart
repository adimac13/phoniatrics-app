import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/theme_color.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';

class AppSettings {
  final Locale appLanguage;
  final bool notificationsEnabled;
  final int notificationsHour;
  final int notificationsMinute;
  final ThemeColor color1, color2;
  final DisplayMode displayMode;
  final List<int> subjectiveScoreWeights;

  const AppSettings({
    required this.appLanguage,
    required this.notificationsEnabled,
    required this.notificationsHour,
    required this.notificationsMinute,
    required this.color1,
    required this.color2,
    required this.displayMode,
    required this.subjectiveScoreWeights,
  });

  AppSettings copyWith({
    Locale? appLanguage,
    bool? notificationsEnabled,
    int? notificationsHour,
    int? notificationsMinute,
    ThemeColor? color1,
    ThemeColor? color2,
    DisplayMode? displayMode,
    List<int>? subjectiveScoreWeights,
  }) {
    return AppSettings(
      appLanguage: appLanguage ?? this.appLanguage,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationsHour: notificationsHour ?? this.notificationsHour,
      notificationsMinute: notificationsMinute ?? this.notificationsMinute,
      color1: color1 ?? this.color1,
      color2: color2 ?? this.color2,
      displayMode: displayMode ?? this.displayMode,
      subjectiveScoreWeights:
          subjectiveScoreWeights ?? this.subjectiveScoreWeights,
    );
  }
  factory AppSettings.initial() {
    return AppSettings(
      appLanguage: Locale('pl'),
      notificationsEnabled: false,
      notificationsHour: 18,
      notificationsMinute: 0,
      color1: ThemeColor.white,
      color2: ThemeColor.red,
      displayMode: DisplayMode.standard,
      subjectiveScoreWeights: List.filled(
        voiceParametersWithReferenceRanges.length,
        1,
      ),
    );
  }
}
