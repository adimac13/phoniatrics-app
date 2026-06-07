import 'package:just_audio/just_audio.dart';

class AudioPlayerService extends AudioPlayer{
  Future<void> startPlaying(String ?recordingPath) async{
      await setFilePath(recordingPath!);
      await play();
    }
  void stopPlaying()async{
    stop();
  }

}