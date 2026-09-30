import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/data_handle.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
import 'package:phoniatrics_app/utilities/notification_service.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/views/chat/chat_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/articulation_excercises_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/breathing_excercise_view.dart';
import 'package:phoniatrics_app/views/home_page_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/relaxation_excercises_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/vocal_excercises_view.dart';
import 'package:phoniatrics_app/views/voice_test/voice_checking_view.dart';
import 'package:phoniatrics_app/views/voice_excersises/voice_excercises_view.dart';
import 'package:phoniatrics_app/views/prevention/voice_pathology_prevention_view.dart';
import 'package:phoniatrics_app/views/voice_test/voice_recording_view.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();

  final languageState = LanguageState();
  final progresState = ProgresState();
  
  // Data read
  final (weekSummary, completedExcercises, notificationsEnabled, lastResetDate) = await readData();
  progresState.weekSummary = weekSummary;
  progresState.completedExcercises = completedExcercises;
  progresState.lastResetDate = lastResetDate;
  NotificationService().notificationsEnabled = notificationsEnabled;

  initializeDateFormatting().then((_) => runApp(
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
            '/preventionRoute': (context) => PreventionView(
              languageState: languageState,
              progresState: progresState
            ),

            '/recordingRoute': (context) => RecordingView(),
                
            '/checking': (context) => CheckingView(languageState: languageState),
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
            '/chatRoute' : (context) => ChatView(
              languageState: languageState,
            )
          },
        );
      },
    ),
  ));
}
