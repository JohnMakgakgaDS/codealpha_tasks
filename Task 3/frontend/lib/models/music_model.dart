class MusicModel {
  final String id;
  final String title;
  final String genre;
  final String instrument;
  final double temperature;
  final int length;
  final String audioUrl;
  final String midiUrl;
  final DateTime createdAt;

  MusicModel({
    required this.id,
    required this.title,
    required this.genre,
    required this.instrument,
    required this.temperature,
    required this.length,
    required this.audioUrl,
    required this.midiUrl,
    required this.createdAt,
  });

  factory MusicModel.fromJson(Map<String, dynamic> json) {
    return MusicModel(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Untitled',
      genre: json['genre'] ?? 'classical',
      instrument: json['instrument'] ?? 'piano',
      temperature: (json['temperature'] ?? 0.7).toDouble(),
      length: json['length'] ?? 500,
      audioUrl: json['audio_url'] ?? '',
      midiUrl: json['midi_url'] ?? '',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'genre': genre,
      'instrument': instrument,
      'temperature': temperature,
      'length': length,
      'audio_url': audioUrl,
      'midi_url': midiUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}