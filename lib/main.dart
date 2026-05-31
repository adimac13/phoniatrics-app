import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/views/articulation_excercises_view.dart';
import 'package:phoniatrics_app/views/breathing_excercise_view.dart';
import 'package:phoniatrics_app/views/home_page_view.dart';
import 'package:phoniatrics_app/views/relaxation_excercises_view.dart';
import 'package:phoniatrics_app/views/vocal_excercises_view.dart';
import 'package:phoniatrics_app/views/voice_checking_view.dart';
import 'package:phoniatrics_app/views/voice_excercises_view.dart';
import 'package:phoniatrics_app/views/voice_pathology_prevention_view.dart';
import 'package:phoniatrics_app/views/voice_recording_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final languageState = LanguageState();

  runApp(
    AnimatedBuilder(
      animation: languageState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Voice Health',
          locale: languageState.locale,
          theme: ThemeData(useMaterial3: false, primarySwatch: Colors.red),
          home: HomeMenuView(languageState: languageState),
          routes: {
            '/exerciseRoute': (context) =>
                ExcercisesView(languageState: languageState),
            '/preventionRoute': (context) => const PreventionView(),
            '/recordingRoute': (context) => 
                RecordingView(languageState: languageState),
            '/checking': (context) => const CheckingView(),
            '/breathingRoute': (context) =>
                BreathingView(languageState: languageState),
            '/vocalRoute': (context) => const VocalView(),
            '/articulationRoute': (context) =>
                const ArticulationExcercisesView(),
            '/realxationRoute': (context) => const RelaxationExcercisesView(),
          },
        );
      },
    ),
  );
}
