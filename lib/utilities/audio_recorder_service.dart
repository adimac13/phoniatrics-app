import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

//TODO Use it in voice_checking_view

class AudioRecorderService extends AudioRecorder{
  final AudioRecorder audioRecorder = AudioRecorder();
  String? recordingPath;
  bool is_recording = false;

  void startRecording() async{
    if (is_recording){
      if (await audioRecorder.hasPermission()){
            final Directory appDocDir = await getApplicationDocumentsDirectory();
            final String filePath = p.join(appDocDir.path, "recording.wav");
            await audioRecorder.start(const RecordConfig(), path: filePath);
            is_recording = true;
        }
      }
    }

  void stopRecording()async{
    if (!is_recording){
      String? filePath = await audioRecorder.stop();
        if (filePath != null){
        is_recording = false;
        recordingPath = filePath;
      }
    }
  }

}