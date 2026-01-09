import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:music_generator_app/providers/music_provider.dart';
import 'package:music_generator_app/widgets/music_player.dart';
import 'package:music_generator_app/widgets/parameter_slider.dart';
import 'package:music_generator_app/widgets/genre_selector.dart';

class GenerateScreen extends StatefulWidget {
  const GenerateScreen({super.key});

  @override
  State<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends State<GenerateScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MusicProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Music'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Genre Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Genre',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GenreSelector(
                      onGenreSelected: (genre) {
                        provider.setSelectedGenre(genre);
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Parameters
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Generation Parameters',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    ParameterSlider(
                      label: 'Temperature (Creativity)',
                      value: provider.temperature,
                      min: 0.1,
                      max: 1.5,
                      onChanged: (value) {
                        provider.setTemperature(value);
                      },
                    ),
                    
                    ParameterSlider(
                      label: 'Length (Notes)',
                      value: provider.length.toDouble(),
                      min: 100,
                      max: 1000,
                      divisions: 9,
                      onChanged: (value) {
                        provider.setLength(value.toInt());
                      },
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Instrument Selection
                    const Text(
                      'Select Instrument',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    DropdownButtonFormField<String>(
                      value: provider.selectedInstrument,
                      items: const [
                        DropdownMenuItem(
                          value: 'piano',
                          child: Text('Piano'),
                        ),
                        DropdownMenuItem(
                          value: 'guitar',
                          child: Text('Guitar'),
                        ),
                        DropdownMenuItem(
                          value: 'strings',
                          child: Text('Strings'),
                        ),
                        DropdownMenuItem(
                          value: 'flute',
                          child: Text('Flute'),
                        ),
                        DropdownMenuItem(
                          value: 'violin',
                          child: Text('Violin'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          provider.setSelectedInstrument(value);
                        }
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Generate Button
            ElevatedButton(
              onPressed: provider.isGenerating
                  ? null
                  : () async {
                      try {
                        await provider.generateMusic();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Music generated successfully!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.deepPurple,
              ),
              child: provider.isGenerating
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text(
                      'Generate Music',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            
            const SizedBox(height: 30),
            
            // Music Player
            if (provider.currentAudioUrl != null)
              MusicPlayer(
                audioUrl: provider.currentAudioUrl!,
                midiUrl: provider.currentMidiUrl ?? '',
                onPlay: () {
                  provider.playAudio(provider.currentAudioUrl!);
                },
                onPause: () {
                  provider.pauseAudio();
                },
                onStop: () {
                  provider.stopAudio();
                },
                isPlaying: provider.isPlaying,
              ),
          ],
        ),
      ),
    );
  }
}