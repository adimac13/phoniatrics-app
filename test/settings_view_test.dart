import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/app/settings/theme_color.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/features/settings/settings_view.dart';

void main() {
  testWidgets('tapping a setting changes it globally', (tester) async {
    final settingsController = SettingsController();
    final today = DateTime.now();
    final exerciseProgress = ExerciseProgress(
      completedExercises: {},
      weekSummary: List.filled(7, 0),
      lastResetDate_weekSummary: today,
      lastResetDate_completedExercises: today,
    );

    await tester.pumpWidget(
      SettingsScope(
        settingsController: settingsController,
        child: MaterialApp(home: SettingsView(exerciseProgress: exerciseProgress)),
      ),
    );
    await tester.pumpAndSettle();

    // Language setting
    
    Finder titleOfSettingPL = find.text('Język');
    Finder titleOfSettingEN = find.text('Language');
    Finder settingOption = find.text('English');

    expect(titleOfSettingPL, findsOneWidget);
    expect(titleOfSettingEN, findsNothing);
    expect(settingOption, findsOneWidget);
    await tester.ensureVisible(settingOption);
    await tester.tap(settingOption);
    await tester.pumpAndSettle();
    expect(settingsController.appLanguage, equals(Locale('en')));


    // Theme setting
    expect(settingsController.color1, equals(ThemeColor.white));
        
    titleOfSettingEN = find.text('Theme');
    final color1Dropdown = find.byType(DropdownMenu).first;

    expect(titleOfSettingEN, findsOneWidget);
    expect(color1Dropdown, findsOneWidget);
    await tester.ensureVisible(color1Dropdown);
    await tester.tap(color1Dropdown);
    await tester.pumpAndSettle();

    final blueOption = find.widgetWithText(MenuItemButton, 'Blue').at(1);
    expect(blueOption, findsOneWidget);
    await tester.ensureVisible(blueOption);
    await tester.tap(blueOption);
    await tester.pumpAndSettle();
    expect(settingsController.color1, equals(ThemeColor.blue));


    // Display mode setting
    expect(settingsController.displayMode, equals(DisplayMode.standard));
    titleOfSettingEN = find.text('Display Mode');
    settingOption = find.text('Simplified').first;
    expect(titleOfSettingEN, findsOneWidget);
    expect(settingOption, findsOneWidget);
    await tester.ensureVisible(settingOption);
    await tester.tap(settingOption);
    await tester.pumpAndSettle();
    expect(settingsController.displayMode, equals(DisplayMode.simplified));

    // Data management setting
    titleOfSettingEN = find.text('Data Management');
    final dataDeletionIcon = find.byIcon(Icons.delete_outline);
    expect(titleOfSettingEN, findsOneWidget);
    expect(dataDeletionIcon, findsOneWidget);
    await tester.ensureVisible(dataDeletionIcon);
    await tester.tap(dataDeletionIcon);
    await tester.pumpAndSettle();
    
    final confirmDeletionButton = find.text('OK');
    expect(confirmDeletionButton, findsOneWidget);
    await tester.tap(confirmDeletionButton);
    await tester.pumpAndSettle();
    expect(settingsController.appLanguage, equals(Locale('pl')));

  });
}