import 'package:flutter/material.dart';

class GenreSelector extends StatefulWidget {
  final ValueChanged<String> onGenreSelected;

  const GenreSelector({
    super.key,
    required this.onGenreSelected,
  });

  @override
  State<GenreSelector> createState() => _GenreSelectorState();
}

class _GenreSelectorState extends State<GenreSelector> {
  String _selectedGenre = 'classical';

  final List<Map<String, dynamic>> genres = [
    {
      'id': 'classical',
      'name': 'Classical',
      'color': Colors.blue,
      'icon': Icons.music_note,
    },
    {
      'id': 'jazz',
      'name': 'Jazz',
      'color': Colors.orange,
      'icon': Icons.piano,
    },
    {
      'id': 'pop',
      'name': 'Pop',
      'color': Colors.pink,
      'icon': Icons.graphic_eq,
    },
    {
      'id': 'rock',
      'name': 'Rock',
      'color': Colors.red,
      'icon': Icons.volume_up, // Changed from Icons.guitar
    },
    {
      'id': 'electronic',
      'name': 'Electronic',
      'color': Colors.purple,
      'icon': Icons.electrical_services,
    },
  ];

  @override
  void initState() {
    super.initState();
    widget.onGenreSelected(_selectedGenre);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: genres.map((genre) {
        final isSelected = _selectedGenre == genre['id'];
        final Color color = genre['color'] as Color;
        final IconData icon = genre['icon'] as IconData;
        
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedGenre = genre['id'] as String;
            });
            widget.onGenreSelected(genre['id'] as String);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? color : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: isSelected ? color : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  genre['name'] as String,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : color,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}