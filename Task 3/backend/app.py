
from flask import Flask, request, jsonify, send_file
from flask_cors import CORS
import os
import json
import numpy as np
from music_generator import MusicGenerator
from midi_utils import convert_to_midi, save_midi_file, convert_midi_to_audio
import tempfile

app = Flask(__name__)
CORS(app)

# Initialize music generator
generator = MusicGenerator()

# Create directories
os.makedirs('static/generated', exist_ok=True)
os.makedirs('static/audio', exist_ok=True)

@app.route('/')
def home():
    return jsonify({"message": "Music Generation AI API"})

@app.route('/api/generate', methods=['POST'])
def generate_music():
    """
    Generate music based on parameters
    Expected JSON:
    {
        "genre": "classical",
        "length": 500,
        "temperature": 0.7,
        "instrument": "piano"
    }
    """
    try:
        data = request.json
        genre = data.get('genre', 'classical')
        length = data.get('length', 500)
        temperature = data.get('temperature', 0.7)
        instrument = data.get('instrument', 'piano')
        
        # Generate music sequence
        sequence = generator.generate(
            genre=genre,
            length=length,
            temperature=temperature
        )
        
        # Convert to MIDI
        midi_data = convert_to_midi(sequence, instrument=instrument)
        
        # Save files
        midi_filename = f"generated_{genre}_{np.random.randint(1000)}.mid"
        midi_path = os.path.join('static/generated', midi_filename)
        save_midi_file(midi_data, midi_path)
        
        # Convert to audio
        audio_filename = f"audio_{midi_filename.replace('.mid', '.wav')}"
        audio_path = os.path.join('static/audio', audio_filename)
        convert_midi_to_audio(midi_path, audio_path)
        
        return jsonify({
            "success": True,
            "midi_url": f"/static/generated/{midi_filename}",
            "audio_url": f"/static/audio/{audio_filename}",
            "sequence": sequence[:100]  # Return first 100 notes for preview
        })
        
    except Exception as e:
        return jsonify({"success": False, "error": str(e)}), 400

@app.route('/api/train', methods=['POST'])
def train_model():
    """Train or retrain the model"""
    try:
        data = request.json
        genre = data.get('genre', 'classical')
        epochs = data.get('epochs', 50)
        batch_size = data.get('batch_size', 64)
        
        # This would trigger training
        # In production, you'd want this to run asynchronously
        generator.train_model(
            genre=genre,
            epochs=epochs,
            batch_size=batch_size
        )
        
        return jsonify({
            "success": True,
            "message": f"Training started for {genre} genre"
        })
        
    except Exception as e:
        return jsonify({"success": False, "error": str(e)}), 400

@app.route('/api/genres', methods=['GET'])
def get_genres():
    """Get available genres"""
    genres = ['classical', 'jazz', 'pop', 'rock', 'electronic']
    return jsonify({"genres": genres})

@app.route('/api/instruments', methods=['GET'])
def get_instruments():
    """Get available instruments"""
    instruments = [
        {"id": 0, "name": "piano"},
        {"id": 24, "name": "guitar"},
        {"id": 48, "name": "strings"},
        {"id": 73, "name": "flute"},
        {"id": 40, "name": "violin"}
    ]
    return jsonify({"instruments": instruments})

@app.route('/api/upload', methods=['POST'])
def upload_midi():
    """Upload MIDI files for training"""
    if 'file' not in request.files:
        return jsonify({"success": False, "error": "No file uploaded"}), 400
    
    file = request.files['file']
    genre = request.form.get('genre', 'classical')
    
    if file.filename.endswith('.mid'):
        # Save file
        filename = f"uploaded_{genre}_{file.filename}"
        filepath = os.path.join('data/uploaded', filename)
        os.makedirs('data/uploaded', exist_ok=True)
        file.save(filepath)
        
        return jsonify({
            "success": True,
            "message": f"File uploaded for {genre} genre",
            "filename": filename
        })
    
    return jsonify({"success": False, "error": "Invalid file format"}), 400

if __name__ == '__main__':
    app.run(debug=True, port=5000)