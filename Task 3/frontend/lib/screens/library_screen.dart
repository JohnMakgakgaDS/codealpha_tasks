import 'package:flutter/material.dart';
import 'package:music_generator_app/models/music_model.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final List<MusicModel> _generatedMusic = [
    MusicModel(
      id: '1',
      title: 'Classical Sonata',
      genre: 'classical',
      instrument: 'piano',
      temperature: 0.7,
      length: 500,
      audioUrl: '',
      midiUrl: '',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    MusicModel(
      id: '2',
      title: 'Jazz Improvisation',
      genre: 'jazz',
      instrument: 'piano',
      temperature: 0.9,
      length: 600,
      audioUrl: '',
      midiUrl: '',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    MusicModel(
      id: '3',
      title: 'Electronic Beat',
      genre: 'electronic',
      instrument: 'strings',
      temperature: 0.5,
      length: 400,
      audioUrl: '',
      midiUrl: '',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Music Library'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              // Filter functionality
              _showFilterDialog(context);
            },
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: _generatedMusic.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.music_off,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No music generated yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Generate some music first!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _generatedMusic.length,
              itemBuilder: (context, index) {
                final music = _generatedMusic[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _getGenreColor(music.genre),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Icon(
                        _getGenreIcon(music.genre),
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      music.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _buildChip('${music.genre[0].toUpperCase()}${music.genre.substring(1)}',
                                _getGenreColor(music.genre)),
                            const SizedBox(width: 8),
                            _buildChip(music.instrument, Colors.deepPurple),
                            const SizedBox(width: 8),
                            _buildChip('Temp: ${music.temperature}', Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Created: ${_formatDate(music.createdAt)}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            _playMusic(music);
                          },
                          icon: const Icon(Icons.play_arrow),
                          color: Colors.green,
                        ),
                        IconButton(
                          onPressed: () {
                            _downloadMusic(music);
                          },
                          icon: const Icon(Icons.download),
                          color: Colors.blue,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Color _getGenreColor(String genre) {
    switch (genre) {
      case 'classical':
        return Colors.blue;
      case 'jazz':
        return Colors.orange;
      case 'pop':
        return Colors.pink;
      case 'rock':
        return Colors.red;
      case 'electronic':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getGenreIcon(String genre) {
    switch (genre) {
      case 'classical':
        return Icons.music_note;
      case 'jazz':
        return Icons.piano;
      case 'pop':
        return Icons.graphic_eq;
      case 'rock':
        return Icons.volume_up; // Replaced guitar with volume_up
      case 'electronic':
        return Icons.electrical_services;
      default:
        return Icons.music_note;
    }
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _playMusic(MusicModel music) {
    // Implement play functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Playing: ${music.title}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _downloadMusic(MusicModel music) {
    // Implement download functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Downloading: ${music.title}'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Music'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFilterOption('Classical'),
              _buildFilterOption('Jazz'),
              _buildFilterOption('Pop'),
              _buildFilterOption('Rock'),
              _buildFilterOption('Electronic'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterOption(String genre) {
    return CheckboxListTile(
      title: Text(genre),
      value: true,
      onChanged: (value) {},
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}