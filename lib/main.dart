import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/data_handle.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/settings/notification_service.dart';
import 'package:phoniatrics_app/utilities/settings/settings_controller.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/settings/settings_service.dart';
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
  
  final notificationService = NotificationService();
  await notificationService.init();

  final settingsService = SettingsService();

  final settingsController = SettingsController(notificationService, settingsService);
  await settingsController.load();
  
  // final languageState = LanguageState();
  final progresState = ProgresState();
  
  // Data read
  final (weekSummary, completedExcercises, lastResetDate) = await readData();
  progresState.weekSummary = weekSummary;
  progresState.completedExcercises = completedExcercises;
  progresState.lastResetDate = lastResetDate;

  initializeDateFormatting().then((_) => runApp(
    SettingsScope(
      settingsController: settingsController,
      child: MaterialApp(
          theme: ThemeData(useMaterial3: false, primarySwatch: Colors.red),
          home: HomeMenuView(),
          routes: {
            '/exerciseRoute': (context) => ExcercisesView(
              progresState: progresState,
            ),

            '/preventionRoute': (context) => PreventionView(
              progresState: progresState
            ),

            '/recordingRoute': (context) => RecordingView(),
                
            '/checking': (context) => CheckingView(),

            '/breathingRoute': (context) => BreathingView(
              progresState: progresState,
            ),

            '/vocalRoute': (context) => VocalView(
              progresState: progresState,
            ),

            '/articulationRoute': (context) => ArticulationExcercisesView(
              progresState: progresState,
            ),
            
            '/relaxationRoute': (context) => RelaxationExcercisesView(
              progresState: progresState,
            ),

            '/chatRoute' : (context) => ChatView(
            )
          },
        ),
      )
    )
  );
}
