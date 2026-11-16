import 'dart:async';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/voice_test/voice_analysis.dart';

class RecordingView extends StatefulWidget {
  const RecordingView({super.key});

  @override
  State<RecordingView> createState() => _RecordingViewState();
}

class _RecordingViewState extends State<RecordingView>
    with SingleTickerProviderStateMixin {
  late final RecorderController recorderController;
  late final AnimationController progressController;
  bool isRecording = false;
  int milliseconds = 5000;

  @override
  void initState() {
    super.initState();
    recorderController = RecorderController();
    progressController =
        AnimationController(
          vsync: this,
          duration: Duration(milliseconds: milliseconds),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _stopRecording();
          }
        });

    _startRecording();
  }

  Future<void> _startRecording() async {
    final hasPermission = await recorderController.checkPermission();
    if (!hasPermission) return;

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/voice_recording.wav';

    progressController.forward();

    await recorderController.record(
      path: path,
      recorderSettings: const RecorderSettings(
        sampleRate: 16000,
        androidEncoderSettings: AndroidEncoderSettings(
          androidEncoder: AndroidEncoder.wav,
        ),
        iosEncoderSettings: IosEncoderSetting(
          iosEncoder: IosEncoder.kAudioFormatLinearPCM,
        ),
      ),
    );

    if (mounted) {
      setState(() {
        isRecording = true;
      });
    }
  }

  Future<void> _stopRecording() async {
    if (!isRecording) return;

    final path = await recorderController.stop(false);
    progressController.stop();
    if (!mounted) return;

    setState(() {
      isRecording = false;
    });

    if (path != null) {
      debugPrint('Saved recording: $path');
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => AnalysisView(recordingPath: path)),
    );
  }

  @override
  void dispose() {
    recorderController.dispose();
    progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progressController,
      builder: (context, child) {
        final remainingTime = 5.0 * (1.0 - progressController.value);
        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  SettingsScope.of(context).color1.color,
                  SettingsScope.of(context).color2.color,
                ],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText.title(
                    textPL: 'Nagrywanie...',
                    textENG: 'Recording...',
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 24),
                  AppText.heading1(
                    textPL: remainingTime.toStringAsFixed(2),
                    textENG: remainingTime.toStringAsFixed(2),
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsetsGeometry.symmetric(
                        horizontal: 8.0,
                      ),
                      child: LinearProgressIndicator(
                        value: progressController.value,
                        minHeight: 10,
                        backgroundColor: Colors.white.withAlpha(60),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  AudioWaveforms(
                    enableGesture: true,
                    size: Size(MediaQuery.of(context).size.width * 0.8, 120),
                    recorderController: recorderController,
                    waveStyle: WaveStyle(
                      waveColor: Theme.of(context).primaryColor,
                      extendWaveform: true,
                      showMiddleLine: false,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white.withAlpha(50),
                    ),
                    padding: const EdgeInsets.only(left: 18),
                    margin: const EdgeInsets.symmetric(horizontal: 15),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _stopRecording,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor
                          .withAlpha(130),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: AppText.title(
                        textPL: 'Zatrzymaj nagrywanie',
                        textENG: 'Stop recording',
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
