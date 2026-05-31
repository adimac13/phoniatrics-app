import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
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
  final progresState = ProgresState();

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
            '/exerciseRoute': (context) => ExcercisesView(
              languageState: languageState,
              progresState: progresState,
            ),
            '/preventionRoute': (context) => const PreventionView(),

            '/recordingRoute': (context) =>
                RecordingView(languageState: languageState),
            '/checking': (context) => const CheckingView(),
            '/breathingRoute': (context) => BreathingView(
              languageState: languageState,
              progresState: progresState,
            ),
            '/vocalRoute': (context) => VocalView(
              languageState: languageState,
              progresState: progresState,
            ),
            '/articulationRoute': (context) => ArticulationExcercisesView(
              languageState: languageState,
              progresState: progresState,
            ),
            '/realxationRoute': (context) => RelaxationExcercisesView(
              languageState: languageState,
              progresState: progresState,
            ),
          },
        );
      },
    ),
  );
}
