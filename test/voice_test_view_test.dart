import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';

void main() {
  testWidgets('basic analysis saves the voice score', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final messenger = tester.binding.defaultBinaryMessenger;
    // Basic analysis needs neither a cached ONNX model nor an actual player.
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('simform_audio_waveforms_plugin/methods'),
      (call) async => call.method == 'getDuration' ? 1000 : true,
    );
    final settingsController = SettingsController();
    await tester.pumpWidget(
      SettingsScope(
        settingsController: settingsController,
        child: const MaterialApp(
          home: VoiceAnalysisView(recordingPath: 'test.wav'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final basic = find.text('Analiza prosta');
    await tester.ensureVisible(basic);
    await tester.tap(basic);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('voice_subjective_scores')!.length, 1);
  });
}

