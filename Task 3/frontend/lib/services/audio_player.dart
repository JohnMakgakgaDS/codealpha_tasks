import 'package:audioplayers/audioplayers.dart';

class AudioPlayerService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  Future<void> play(String url) async {
    await _audioPlayer.play(UrlSource(url));
  }
  
  Future<void> pause() async {
    await _audioPlayer.pause();
  }
  
  Future<void> stop() async {
    await _audioPlayer.stop();
  }
  
  Stream<PlayerState> get onPlayerStateChanged =>
      _audioPlayer.onPlayerStateChanged;
      
  Stream<void> get onPlayerCompletion =>
      _audioPlayer.onPlayerComplete;
}