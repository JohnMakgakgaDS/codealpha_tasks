import 'package:flutter/material.dart';
import 'package:music_generator_app/screens/generate_screen.dart';
import 'package:music_generator_app/screens/train_screen.dart';
import 'package:music_generator_app/screens/library_screen.dart';
import 'package:music_generator_app/utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    GenerateScreen(),
    TrainScreen(),
    LibraryScreen(),
  ];

  static const List<BottomNavigationBarItem> _navItems = [
    BottomNavigationBarItem(
      icon: Icon(Icons.music_note),
      label: 'Generate',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.model_training),
      label: 'Train',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.library_music),
      label: 'Library',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.music_note, color: Colors.deepPurple),
            const SizedBox(width: 8),
            const Text(AppConstants.appName),
            const Spacer(),
            Text(
              'v${AppConstants.appVersion}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 2,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: _navItems,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}