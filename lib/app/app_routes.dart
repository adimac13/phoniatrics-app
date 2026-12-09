/// Named route table with paths to feature views.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/features/chat/chat_view.dart';
import 'package:phoniatrics_app/features/information/information_view.dart';
import 'package:phoniatrics_app/features/prevention/prevention_view.dart';
import 'package:phoniatrics_app/features/settings/settings_view.dart';
import 'package:phoniatrics_app/features/exercises/exercises_view.dart';
import 'package:phoniatrics_app/features/voice_test/instructions/voice_instructions_view.dart';
import 'package:phoniatrics_app/features/voice_test/recording/voice_recording_view.dart';

/// Builds the named route map, passing [exerciseProgress] to views that
/// display or update exercise progress.
Map<String, WidgetBuilder> appRoutes(ExerciseProgress exerciseProgress) {
  return {
    '/exerciseRoute': (context) =>
        ExercisesView(exerciseProgress: exerciseProgress),
        

    '/preventionRoute': (context) =>
        PreventionView(exerciseProgress: exerciseProgress),

    '/recordingRoute': (context) => VoiceRecordingView(),

    '/checking': (context) => VoiceInstructionsView(),

    '/chatRoute': (context) => ChatView(),

    '/settingsRoute': (context) =>
        SettingsView(exerciseProgress: exerciseProgress),

    '/informationRoute': (context) => InformationView(),
  };
}