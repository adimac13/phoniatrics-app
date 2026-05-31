import 'package:just_audio/just_audio.dart';

class AudioPlayerService extends AudioPlayer{
  bool playing = false;

  void startPlaying(String ?recordingPath) async{
      await setFilePath(recordingPath!);
      play();
      playing = true;
    }

  void stopPlaying()async{
    stop();
    playing = false;
  }

}