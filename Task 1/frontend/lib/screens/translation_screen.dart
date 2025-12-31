import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:clipboard/clipboard.dart';
import '../services/translation_service.dart';

class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  final TextEditingController _textController = TextEditingController();
  final FlutterTts _tts = FlutterTts();
  String _selectedSourceLang = 'auto';
  String _selectedTargetLang = 'en';
  Map<String, dynamic>? _translationResult;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TranslationService>().fetchLanguages();
    });
  }
  
  void _translateText() async {
    if (_textController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter text to translate')),
      );
      return;
    }
    
    final service = context.read<TranslationService>();
    final result = await service.translateText(
      text: _textController.text,
      sourceLang: _selectedSourceLang,
      targetLang: _selectedTargetLang,
    );
    
    if (result != null) {
      setState(() {
        _translationResult = result;
      });
    } else if (service.error.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(service.error)),
      );
    }
  }
  
  Future<void> _speakText(String text) async {
    await _tts.setLanguage(_selectedTargetLang);
    await _tts.speak(text);
  }
  
  void _copyToClipboard(String text) {
    FlutterClipboard.copy(text).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied to clipboard')),
      );
    });
  }
  
  void _swapLanguages() {
    setState(() {
      final temp = _selectedSourceLang;
      _selectedSourceLang = _selectedTargetLang;
      _selectedTargetLang = temp;
      _translationResult = null;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final service = context.watch<TranslationService>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Language Translator'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Language Selection Row
            Row(
              children: [
                Expanded(
                  child: _buildLanguageDropdown(
                    value: _selectedSourceLang,
                    label: 'From',
                    onChanged: (value) {
                      setState(() {
                        _selectedSourceLang = value!;
                      });
                    },
                    service: service,
                  ),
                ),
                IconButton(
                  onPressed: _swapLanguages,
                  icon: const Icon(Icons.swap_horiz),
                  color: Colors.blue,
                ),
                Expanded(
                  child: _buildLanguageDropdown(
                    value: _selectedTargetLang,
                    label: 'To',
                    onChanged: (value) {
                      setState(() {
                        _selectedTargetLang = value!;
                      });
                    },
                    service: service,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Source Text Input
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter Text',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _textController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Type text to translate...',
                        border: InputBorder.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Translate Button
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: service.isLoading ? null : _translateText,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: service.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'TRANSLATE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            
            // Translation Result
            if (_translationResult != null) ...[
              const SizedBox(height: 30),
              Card(
                elevation: 2,
                color: Colors.grey[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Translation',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue,
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => _speakText(
                                  _translationResult!['translated_text'],
                                ),
                                icon: const Icon(Icons.volume_up),
                                color: Colors.blue,
                              ),
                              IconButton(
                                onPressed: () => _copyToClipboard(
                                  _translationResult!['translated_text'],
                                ),
                                icon: const Icon(Icons.copy),
                                color: Colors.blue,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _translationResult!['translated_text'],
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            // Error Display
            if (service.error.isNotEmpty && !service.isLoading) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        service.error,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Info for testing
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'For Testing:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Backend runs at http://localhost:5000\n'
                    '• For Android emulator: Use http://10.0.2.2:5000\n'
                    '• For real Google API: Add API key to .env file',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLanguageDropdown({
    required String value,
    required String label,
    required Function(String?) onChanged,
    required TranslationService service,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            DropdownButton<String>(
              value: value,
              isExpanded: true,
              underline: const SizedBox(),
              items: [
                ...service.languages.map((lang) {
                  return DropdownMenuItem<String>(
                    value: lang['code'],
                    child: Text(lang['name']!),
                  );
                }),
              ],
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}