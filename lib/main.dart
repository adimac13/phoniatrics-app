import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/data_handle.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/settings/settings_controller.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/views/chat/chat_view.dart';
import 'package:phoniatrics_app/views/settings/settings_view.dart';
import 'package:phoniatrics_app/views/information/information_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/articulation_excercises_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/breathing_excercise_view.dart';
import 'package:phoniatrics_app/views/home_page_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/relaxation_excercises_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/vocal_excercises_view.dart';
import 'package:phoniatrics_app/views/voice_test/voice_instructions/voice_instructions_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/voice_excercises_view.dart';
import 'package:phoniatrics_app/views/prevention/voice_pathology_prevention_view.dart';
import 'package:phoniatrics_app/views/voice_test/voice_recording/voice_recording_view.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:color_type_converter/color_type_converter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsController = SettingsController();
  await settingsController.init();

  final (
    weekSummary,
    completedExercises,
    lastResetDate_weekSummary,
    lastResetDate_completedExercises,
  ) = await readData();
  final progresState = ProgresState(
    completedExercises: completedExercises,
    weekSummary: weekSummary,
    lastResetDate_weekSummary: lastResetDate_weekSummary,
    lastResetDate_completedExercises: lastResetDate_completedExercises,
  );

  initializeDateFormatting().then(
    (_) => runApp(
      SettingsScope(
        settingsController: settingsController,
        child: Builder(
          builder: (context) {
            final mainColor = SettingsScope.of(context).mainColor;

            return MaterialApp(
              theme: ThemeData(
                useMaterial3: false,
                primarySwatch: ColorConverter<MaterialColor>().convert(
                  mainColor,
                ),
              ),
              home: HomeMenuView(),
              routes: {
                '/exerciseRoute': (context) =>
                    ExcercisesView(progresState: progresState),

                '/preventionRoute': (context) =>
                    PreventionView(progresState: progresState),

                '/recordingRoute': (context) => RecordingView(),

                '/checking': (context) => CheckingView(),

                '/breathingRoute': (context) =>
                    BreathingView(progresState: progresState),

                '/vocalRoute': (context) =>
                    VocalView(progresState: progresState),

                '/articulationRoute': (context) =>
                    ArticulationExcercisesView(progresState: progresState),

                '/relaxationRoute': (context) =>
                    RelaxationExcercisesView(progresState: progresState),

                '/chatRoute': (context) => ChatView(),

                '/settingsRoute': (context) => SettingsView(progresState: progresState),

                '/informationRoute': (context) => InformationView(),
              },
            );
          },
        ),
      ),
    ),
  );
}
