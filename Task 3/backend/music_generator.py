import numpy as np
import tensorflow as tf
from preprocessing import MIDIPreprocessor
from model_training import MusicModel
import os
import pickle

class MusicGenerator:
    def __init__(self, model_dir='models'):
        self.model_dir = model_dir
        self.models = {}
        self.preprocessors = {}
        self.load_existing_models()
        
    def load_existing_models(self):
        """Load existing trained models"""
        if os.path.exists(self.model_dir):
            for genre in ['classical', 'jazz', 'pop']:
                model_path = os.path.join(self.model_dir, f'{genre}_model.h5')
                vocab_path = os.path.join(self.model_dir, f'{genre}_vocab.pkl')
                
                if os.path.exists(model_path) and os.path.exists(vocab_path):
                    try:
                        # Load vocabulary
                        with open(vocab_path, 'rb') as f:
                            vocab_data = pickle.load(f)
                            preprocessor = MIDIPreprocessor()
                            preprocessor.note_to_int = vocab_data['note_to_int']
                            preprocessor.int_to_note = vocab_data['int_to_note']
                            preprocessor.vocab_size = vocab_data['vocab_size']
                            
                        # Load model
                        model = MusicModel(preprocessor.vocab_size)
                        model.load_model(model_path)
                        
                        self.models[genre] = model
                        self.preprocessors[genre] = preprocessor
                        
                        print(f"Loaded {genre} model")
                        
                    except Exception as e:
                        print(f"Error loading {genre} model: {str(e)}")
    
    def generate(self, genre='classical', length=500, temperature=0.7):
        """Generate music sequence"""
        if genre not in self.models:
            raise ValueError(f"No model available for genre: {genre}")
        
        model = self.models[genre]
        preprocessor = self.preprocessors[genre]
        
        # Start with random sequence
        start = np.random.randint(0, preprocessor.vocab_size - preprocessor.sequence_length)
        pattern = list(range(start, start + preprocessor.sequence_length))
        pattern = [p % preprocessor.vocab_size for p in pattern]
        
        # Generate sequence
        output = []
        for _ in range(length):
            # Prepare input
            prediction_input = np.reshape(pattern, (1, len(pattern), 1))
            prediction_input = prediction_input / float(preprocessor.vocab_size)
            
            # Make prediction
            prediction = model.model.predict(prediction_input, verbose=0)[0]
            
            # Apply temperature
            prediction = np.log(prediction) / temperature
            exp_preds = np.exp(prediction)
            prediction = exp_preds / np.sum(exp_preds)
            
            # Sample from prediction
            index = np.random.choice(range(preprocessor.vocab_size), p=prediction)
            
            # Convert to note
            result = preprocessor.int_to_note[index]
            output.append(result)
            
            # Update pattern
            pattern.append(index)
            pattern = pattern[1:]
        
        return output
    
    def train_model(self, genre='classical', epochs=50, batch_size=64):
        """Train a new model for specific genre"""
        from preprocessing import MIDIPreprocessor
        from model_training import MusicModel
        
        # Prepare data
        data_dir = f'data/{genre}'
        preprocessor = MIDIPreprocessor()
        X, y, _ = preprocessor.process_dataset(data_dir, genre)
        
        # Build and train model
        model = MusicModel(preprocessor.vocab_size)
        history = model.train(X, y, epochs=epochs, batch_size=batch_size)
        
        # Save model and vocabulary
        os.makedirs(self.model_dir, exist_ok=True)
        
        model.save_model(os.path.join(self.model_dir, f'{genre}_model.h5'))
        
        vocab_data = {
            'note_to_int': preprocessor.note_to_int,
            'int_to_note': preprocessor.int_to_note,
            'vocab_size': preprocessor.vocab_size
        }
        
        with open(os.path.join(self.model_dir, f'{genre}_vocab.pkl'), 'wb') as f:
            pickle.dump(vocab_data, f)
        
        # Update loaded models
        self.models[genre] = model
        self.preprocessors[genre] = preprocessor
        
        return history