import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/translation_screen.dart';
import 'services/translation_service.dart';

void main() {
  runApp(const TranslationApp());
}

class TranslationApp extends StatelessWidget {
  const TranslationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TranslationService()),
      ],
      child: MaterialApp(
        title: 'Language Translator',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const TranslationScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}