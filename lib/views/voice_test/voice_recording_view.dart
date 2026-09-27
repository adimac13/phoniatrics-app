import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/voice_test/voice_analysis.dart';


class RecordingView extends StatefulWidget {
  final LanguageState? languageState;
  const RecordingView({super.key, this.languageState});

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

  Future <void> _startRecording() async{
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

    Navigator.pushReplacement(context, 
    MaterialPageRoute(builder: (_) => AnalysisView(languageState: widget.languageState, recordingPath: path,)));
  }

  @override
  void dispose() {
    recorderController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7FAFF), Color.fromARGB(255, 223, 108, 127)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TitleText(
                textPL: 'Nagrywanie...',
                textENG: 'Recording...',
                isPolish: isPolish,
                color: Colors.red,
              ),
              const SizedBox(height: 24),
              AudioWaveforms(
                enableGesture: true,
                size: Size(MediaQuery.of(context).size.width * 0.8, 120),
                recorderController: recorderController,
                waveStyle: const WaveStyle(
                  waveColor: Colors.red,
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
                      backgroundColor: const Color.fromARGB(255, 219, 125, 125),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TitleText(textPL: 'Zatrzymaj nagrywanie', textENG: 'Stop recording', isPolish: isPolish, color: Colors.white),
                  ),
                
                ),
            ],
          ),
        ),
      ),
    );
  }

}
