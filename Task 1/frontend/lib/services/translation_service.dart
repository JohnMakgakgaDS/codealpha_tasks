import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class TranslationService extends ChangeNotifier {
  final String _baseUrl = 'http://10.0.2.2:5000'; // For Android emulator
  // For iOS simulator: 'http://localhost:5000'
  // For physical device: Use your computer's IP
  
  List<Map<String, String>> _languages = [];
  bool _isLoading = false;
  String _error = '';
  
  List<Map<String, String>> get languages => _languages;
  bool get isLoading => _isLoading;
  String get error => _error;
  
  Future<void> fetchLanguages() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/languages'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        // FIX: Explicitly cast to String and create properly typed map
        _languages = data.entries.map<Map<String, String>>((entry) {
          return {
            'code': entry.key,
            'name': entry.value.toString() // Explicitly convert to String
          };
        }).toList();
        
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching languages: $e');
      }
    }
  }
  
  Future<Map<String, dynamic>?> translateText({
    required String text,
    required String sourceLang,
    required String targetLang,
  }) async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/translate'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'text': text,
          'source_lang': sourceLang,
          'target_lang': targetLang,
        }),
      );
      
      _isLoading = false;
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        notifyListeners();
        return data;
      } else {
        _error = 'Translation failed: ${response.statusCode}';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Network error: $e';
      notifyListeners();
      return null;
    }
  }
}