import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_view.dart';
import 'package:phoniatrics_app/glos_ffi.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late File dummyWav;

  setUp(() {
    dummyWav = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}test_voice_dummy.wav',
    )..writeAsBytesSync(Uint8List(100));
  });

  tearDown(() {
    GlosFfi.sprawdzNagranieTestOverride = null;
    GlosFfi.analizujPlikTestOverride = null;
    if (dummyWav.existsSync()) dummyWav.deleteSync();
  });

  testWidgets('basic analysis saves the voice score', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('simform_audio_waveforms_plugin/methods'),
      (call) async => call.method == 'getDuration' ? 1000 : true,
    );

    GlosFfi.sprawdzNagranieTestOverride = (_, _) async => {
      'fs_hz': 16000.0,
      'czas_s': 5.0,
      'czas_samogloski_s': 4.0,
      'za_krotkie': false,
      'pewnosc_ok': true,
      'pewnosc_przypisania': 0.95,
      'snr_db': 30.0,
      'przesterowanie_frakcja': 0.0,
      'wariant': 'gornoprzepustowy',
      'ostrzezenia': <String>[],
    };
    GlosFfi.analizujPlikTestOverride = (_, __) async => {
      'samogloski': {
        'a': {
          'cechy': {
            'jitter_local_%': 0.4,
            'shimmer_local_%': 2.0,
            'hnr_cc_db': 22.0,
          },
        },
      },
    };

    final settingsController = SettingsController();
    await tester.pumpWidget(
      SettingsScope(
        settingsController: settingsController,
        child: MaterialApp(
          home: VoiceAnalysisView(recordingPath: dummyWav.path),
        ),
      ),
    );
    for (int i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    final basic = find.text('Analiza prosta');
    await tester.ensureVisible(basic);
    await tester.pump();
    await tester.tap(basic);
    await tester.pump();
    for (int i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('voice_subjective_scores')!.length, 1);
  });
}
