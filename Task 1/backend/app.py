from flask import Flask, request, jsonify
from flask_cors import CORS
import requests
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

app = Flask(__name__)
CORS(app)  # Enable CORS for Flutter app

# Configuration
GOOGLE_API_KEY = os.getenv('GOOGLE_API_KEY')
GOOGLE_TRANSLATE_URL = "https://translation.googleapis.com/language/translate/v2"

# Mock translation for testing (remove when using real API)
def mock_translation(text, target_lang, source_lang='auto'):
    """Mock translation function for testing without API key"""
    languages = {
        'en': 'English', 'es': 'Spanish', 'fr': 'French', 
        'de': 'German', 'zh': 'Chinese', 'ja': 'Japanese',
        'hi': 'Hindi', 'ar': 'Arabic', 'ru': 'Russian'
    }
    source_name = languages.get(source_lang, source_lang)
    target_name = languages.get(target_lang, target_lang)
    return f"[{source_name} → {target_name}]: {text}"

def translate_google(text, target_lang, source_lang='auto'):
    """Translate using Google Translate API"""
    if not GOOGLE_API_KEY:
        # Fallback to mock if no API key
        return mock_translation(text, target_lang, source_lang)
    
    params = {
        'q': text,
        'target': target_lang,
        'format': 'text'
    }
    
    if source_lang != 'auto':
        params['source'] = source_lang
    
    response = requests.post(
        GOOGLE_TRANSLATE_URL,
        params={'key': GOOGLE_API_KEY},
        json=params
    )
    
    if response.status_code == 200:
        data = response.json()
        return data['data']['translations'][0]['translatedText']
    else:
        return f"Translation error: {response.status_code}"

# Available languages
LANGUAGES = {
    'auto': 'Auto Detect',
    'en': 'English',
    'es': 'Spanish',
    'fr': 'French',
    'de': 'German',
    'zh': 'Chinese',
    'ja': 'Japanese',
    'hi': 'Hindi',
    'ar': 'Arabic',
    'ru': 'Russian',
    'pt': 'Portuguese',
    'it': 'Italian',
    'ko': 'Korean',
    'tr': 'Turkish'
}

@app.route('/api/languages', methods=['GET'])
def get_languages():
    """Get list of available languages"""
    return jsonify(LANGUAGES)

@app.route('/api/translate', methods=['POST'])
def translate():
    """Translate text endpoint"""
    try:
        data = request.json
        text = data.get('text', '')
        target_lang = data.get('target_lang', 'en')
        source_lang = data.get('source_lang', 'auto')
        
        if not text:
            return jsonify({'error': 'No text provided'}), 400
        
        # Translate the text
        translated_text = translate_google(text, target_lang, source_lang)
        
        return jsonify({
            'original_text': text,
            'translated_text': translated_text,
            'source_lang': source_lang,
            'target_lang': target_lang
        })
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({'status': 'healthy', 'service': 'translation-api'})

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)