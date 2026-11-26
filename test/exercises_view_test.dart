import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart'
    as platform;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/exercises/exercises_view.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';

void main() {
  testWidgets('setting exercise as completed marks it in exerciseProgress', (
    tester,
  ) async {
    platform.VideoPlayerPlatform.instance = _TestVideoPlayer();
    SharedPreferences.setMockInitialValues({});
    final exerciseProgress = ExerciseProgress(
      completedExercises: {},
      weekSummary: List.filled(7, 0),
      lastResetDate_weekSummary: DateTime.now(),
      lastResetDate_completedExercises: DateTime.now(),
    );
    final settingsController = SettingsController();
    await tester.pumpWidget(
      SettingsScope(
        settingsController: settingsController,
        child: MaterialApp(
          home: ExercisesView(exerciseProgress: exerciseProgress),
        ),
      ),
    );

    expect(exerciseProgress.completedExercises.length, 0);

    final exerciseCategory = find.text('Ćwiczenia wokalne');
    expect(exerciseCategory, findsOneWidget);
    await tester.ensureVisible(exerciseCategory);
    await tester.tap(exerciseCategory);
    await tester.pumpAndSettle();

    final exerciseItem = find.textContaining('Mruczando');
    expect(exerciseItem, findsOneWidget);
    await tester.ensureVisible(exerciseItem);
    await tester.tap(exerciseItem);
    await tester.pumpAndSettle();

    final completeButton = find.text('Oznacz jako ukończone');
    expect(completeButton, findsOneWidget);
    await tester.ensureVisible(completeButton);
    await tester.tap(completeButton);
    await tester.pumpAndSettle();

    expect(exerciseProgress.completedExercises.length, 1);
  });
}

// Mock VideoPlayerPlatform to avoid crashes during tests.
class _TestVideoPlayer extends platform.VideoPlayerPlatform {
  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(platform.VideoCreationOptions options) async =>
      1;

  @override
  Stream<platform.VideoEvent> videoEventsFor(int playerId) => Stream.value(
    platform.VideoEvent(
      eventType: platform.VideoEventType.initialized,
      duration: const Duration(seconds: 10),
      size: const Size(640, 360),
    ),
  );

  @override
  Widget buildViewWithOptions(platform.VideoViewOptions options) =>
      const SizedBox.shrink();

  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> dispose(int playerId) async {}
}
