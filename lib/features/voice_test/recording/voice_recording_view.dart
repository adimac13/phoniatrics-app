import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_view.dart';
import 'package:phoniatrics_app/features/voice_test/voice_capture_config.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class VoiceRecordingView extends StatefulWidget {
  const VoiceRecordingView({super.key});

  @override
  State<VoiceRecordingView> createState() => _VoiceRecordingViewState();
}

class _VoiceRecordingViewState extends State<VoiceRecordingView>
    with SingleTickerProviderStateMixin {
  late final AudioRecorder audioRecorder;
  late final AnimationController progressController;
  final List<double> _amplitudes = [];
  StreamSubscription<Amplitude>? _amplitudeSub;
  bool isRecording = false;

  @override
  void initState() {
    super.initState();
    audioRecorder = AudioRecorder();
    progressController =
        AnimationController(
          vsync: this,
          duration: Duration(milliseconds: captureDuration),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _stopRecording();
          }
        });

    _startRecording();
  }

  Future<void> _startRecording() async {
    final hasPermission = await audioRecorder.hasPermission();
    if (!hasPermission) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText.heading1(
              textPL: "Wymagany jest dostęp do mikrofonu",
              textENG: "Microphone access is required",
            ),
          ),
        );
      }
      return;
    }

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/voice_recording.wav';

    _amplitudeSub = audioRecorder
        .onAmplitudeChanged(const Duration(milliseconds: 50))
        .listen((amp) {
          if (!mounted) return;
          final normalized = ((amp.current + 60.0) / 60.0).clamp(0.05, 1.0);
          setState(() {
            _amplitudes.add(normalized);
            if (_amplitudes.length > 60) {
              _amplitudes.removeAt(0);
            }
          });
        });

    progressController.forward();

    await audioRecorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
        autoGain: false,
        echoCancel: false,
        noiseSuppress: false,
        androidConfig: AndroidRecordConfig(
          audioSource: AndroidAudioSource.unprocessed,
        ),
        iosConfig: IosRecordConfig()
      ),
      path: path,
    );

    if (mounted) {
      setState(() {
        isRecording = true;
      });
    }
  }

  Future<void> _stopRecording() async {
    if (!isRecording) return;

    await _amplitudeSub?.cancel();
    _amplitudeSub = null;

    final path = await audioRecorder.stop();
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
      MaterialPageRoute(builder: (_) => VoiceAnalysisView(recordingPath: path)),
    );
  }

  @override
  void dispose() {
    _amplitudeSub?.cancel();
    audioRecorder.dispose();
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
          body: AppBackground(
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
                  Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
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
                  Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: 120,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    margin: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white.withAlpha(50),
                    ),
                    child: CustomPaint(
                      painter: _LiveWaveformPainter(
                        amplitudes: _amplitudes,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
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

class _LiveWaveformPainter extends CustomPainter {
  final List<double> amplitudes;
  final Color color;

  _LiveWaveformPainter({required this.amplitudes, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (amplitudes.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    const int maxBars = 60;
    final step = size.width / maxBars;
    final centerY = size.height / 2;
    final startX = size.width - amplitudes.length * step;

    for (int i = 0; i < amplitudes.length; i++) {
      final halfHeight = (size.height * 0.45) * amplitudes[i];
      final x = startX + i * step;
      canvas.drawLine(
        Offset(x, centerY - halfHeight),
        Offset(x, centerY + halfHeight),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LiveWaveformPainter oldDelegate) => true;
}
