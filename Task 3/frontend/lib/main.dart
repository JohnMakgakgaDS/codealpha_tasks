import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:music_generator_app/providers/music_provider.dart';
import 'package:music_generator_app/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MusicProvider()),
      ],
      child: MaterialApp(
        title: 'AI Music Generator',
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          useMaterial3: true,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}