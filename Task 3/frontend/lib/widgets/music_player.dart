import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MusicPlayer extends StatelessWidget {
  final String audioUrl;
  final String midiUrl;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onStop;
  final bool isPlaying;

  const MusicPlayer({
    super.key,
    required this.audioUrl,
    required this.midiUrl,
    required this.onPlay,
    required this.onPause,
    required this.onStop,
    required this.isPlaying,
  });

  Future<void> _downloadMidi() async {
    final url = Uri.parse(midiUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Generated Music',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Player Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Play Button
                IconButton(
                  onPressed: isPlaying ? null : onPlay,
                  icon: const Icon(Icons.play_arrow),
                  iconSize: 40,
                  color: Colors.green,
                  disabledColor: Colors.grey,
                ),
                
                // Pause Button
                IconButton(
                  onPressed: isPlaying ? onPause : null,
                  icon: const Icon(Icons.pause),
                  iconSize: 40,
                  color: Colors.orange,
                  disabledColor: Colors.grey,
                ),
                
                // Stop Button
                IconButton(
                  onPressed: onStop,
                  icon: const Icon(Icons.stop),
                  iconSize: 40,
                  color: Colors.red,
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Download Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadMidi(),
                    icon: const Icon(Icons.download),
                    label: const Text('Download MIDI'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final url = Uri.parse(audioUrl);
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url);
                      }
                    },
                    icon: const Icon(Icons.audiotrack),
                    label: const Text('Download Audio'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.deepPurple,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    isPlaying ? Icons.music_note : Icons.music_off,
                    color: isPlaying ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isPlaying ? 'Now Playing' : 'Ready to Play',
                    style: TextStyle(
                      color: isPlaying ? Colors.green : Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}