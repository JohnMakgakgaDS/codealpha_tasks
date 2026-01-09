import 'package:flutter/foundation.dart';
import 'package:music_generator_app/services/api_service.dart';
import 'package:music_generator_app/services/audio_player.dart';

class MusicProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AudioPlayerService _audioPlayer = AudioPlayerService();
  
  String? _currentAudioUrl;
  String? _currentMidiUrl;
  String? _selectedGenre;
  double _temperature = 0.7;
  int _length = 500;
  String _selectedInstrument = 'piano';
  
  bool _isGenerating = false;
  bool _isPlaying = false;
  bool _isTraining = false;
  
  // Getters
  String? get currentAudioUrl => _currentAudioUrl;
  String? get currentMidiUrl => _currentMidiUrl;
  String? get selectedGenre => _selectedGenre;
  double get temperature => _temperature;
  int get length => _length;
  String get selectedInstrument => _selectedInstrument;
  bool get isGenerating => _isGenerating;
  bool get isPlaying => _isPlaying;
  bool get isTraining => _isTraining;
  
  // Setters
  void setSelectedGenre(String genre) {
    _selectedGenre = genre;
    notifyListeners();
  }
  
  void setTemperature(double value) {
    _temperature = value;
    notifyListeners();
  }
  
  void setLength(int value) {
    _length = value;
    notifyListeners();
  }
  
  void setSelectedInstrument(String instrument) {
    _selectedInstrument = instrument;
    notifyListeners();
  }
  
  // Generate music
  Future<Map<String, dynamic>> generateMusic() async {
    _isGenerating = true;
    notifyListeners();
    
    try {
      final response = await _apiService.generateMusic(
        genre: _selectedGenre ?? 'classical',
        length: _length,
        temperature: _temperature,
        instrument: _selectedInstrument,
      );
      
      _currentAudioUrl = response['audio_url'];
      _currentMidiUrl = response['midi_url'];
      
      _isGenerating = false;
      notifyListeners();
      
      return response;
    } catch (e) {
      _isGenerating = false;
      notifyListeners();
      rethrow;
    }
  }
  
  // Play audio
  Future<void> playAudio(String url) async {
    try {
      await _audioPlayer.play(url);
      _isPlaying = true;
      notifyListeners();
      
      // Listen for completion
      _audioPlayer.onPlayerCompletion.listen((_) {
        _isPlaying = false;
        notifyListeners();
      });
    } catch (e) {
      print('Error playing audio: $e');
    }
  }
  
  // Pause audio
  Future<void> pauseAudio() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    notifyListeners();
  }
  
  // Stop audio
  Future<void> stopAudio() async {
    await _audioPlayer.stop();
    _isPlaying = false;
    notifyListeners();
  }
  
  // Train model
  Future<void> trainModel(String genre, int epochs) async {
    _isTraining = true;
    notifyListeners();
    
    try {
      await _apiService.trainModel(genre: genre, epochs: epochs);
      _isTraining = false;
      notifyListeners();
    } catch (e) {
      _isTraining = false;
      notifyListeners();
      rethrow;
    }
  }
  
  // Upload MIDI for training
  Future<void> uploadMidi(String filePath, String genre) async {
    try {
      await _apiService.uploadMidi(filePath, genre);
    } catch (e) {
      rethrow;
    }
  }
}