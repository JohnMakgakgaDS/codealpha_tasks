import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:music_generator_app/utils/constants.dart';

class ApiService {
  final String baseUrl = 'http://localhost:5000'; // Change to your server IP
  
  Future<Map<String, dynamic>> generateMusic({
    required String genre,
    required int length,
    required double temperature,
    required String instrument,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/generate'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'genre': genre,
        'length': length,
        'temperature': temperature,
        'instrument': instrument,
      }),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to generate music: ${response.statusCode}');
    }
  }
  
  Future<void> trainModel({
    required String genre,
    required int epochs,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/train'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'genre': genre,
        'epochs': epochs,
      }),
    );
    
    if (response.statusCode != 200) {
      throw Exception('Failed to train model: ${response.statusCode}');
    }
  }
  
  Future<List<String>> getGenres() async {
    final response = await http.get(Uri.parse('$baseUrl/api/genres'));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<String>.from(data['genres']);
    } else {
      throw Exception('Failed to get genres');
    }
  }
  
  Future<void> uploadMidi(String filePath, String genre) async {
    // Implement file upload logic
    // You'll need to use multipart request
    throw UnimplementedError('Upload MIDI not implemented');
  }
}