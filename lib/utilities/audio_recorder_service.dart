import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:audio_waveforms/audio_waveforms.dart';


class AudioRecorderService extends AudioRecorder{
  String? recordingPath;
  bool is_recording = false;

  Future<void> startRecording() async{
    if (!is_recording){
      if (await hasPermission()){
            final Directory appDocDir = await getApplicationDocumentsDirectory();
            final String filePath = p.join(appDocDir.path, "recording.wav");
            await start(const RecordConfig(), path: filePath);
            is_recording = true;
        }
      }
    }

  Future<void> stopRecording()async{
    if (is_recording){
      String? filePath = await stop();
        if (filePath != null){
        is_recording = false;
        recordingPath = filePath;
      }
    }
  }

}