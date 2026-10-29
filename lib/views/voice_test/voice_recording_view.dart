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

class _RecordingViewState extends State<RecordingView> {
  late final RecorderController recorderController;
  bool isRecording = false;

  @override
  void initState() {
    super.initState();
    recorderController = RecorderController();
    _startRecording();
  }

  Future<void> _startRecording() async {
    final hasPermission = await recorderController.checkPermission();
    if (!hasPermission) return;

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/voice_recording.wav';

    await recorderController.record(
      path: path,
      recorderSettings: const RecorderSettings(),
    );

    setState(() {
      isRecording = true;
    });
  }

  Future<void> _stopRecording() async {
    if (!isRecording) return;

    final path = await recorderController.stop(false);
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  color: Colors.white.withOpacity(0.2),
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
  }
}
