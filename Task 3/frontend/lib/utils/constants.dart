import 'package:flutter/material.dart';

class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:5000';
  
  // App Constants
  static const String appName = 'AI Music Generator';
  static const String appVersion = '1.0.0';
  
  // Default Values
  static const double defaultTemperature = 0.7;
  static const int defaultLength = 500;
  static const String defaultGenre = 'classical';
  static const String defaultInstrument = 'piano';
  
  // Colors
  static const List<Color> genreColors = [
    Color(0xFF4285F4), // Blue - Classical
    Color(0xFFEA4335), // Red - Jazz
    Color(0xFFFBBC05), // Yellow - Pop
    Color(0xFF34A853), // Green - Rock
    Color(0xFF8B5CF6), // Purple - Electronic
  ];
  
  // API Endpoints
  static const String generateEndpoint = '/api/generate';
  static const String trainEndpoint = '/api/train';
  static const String genresEndpoint = '/api/genres';
  static const String instrumentsEndpoint = '/api/instruments';
  static const String uploadEndpoint = '/api/upload';
}