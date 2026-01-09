import music21
import numpy as np
from collections import defaultdict
import os

class MIDIPreprocessor:
    def __init__(self, sequence_length=100):
        self.sequence_length = sequence_length
        self.note_to_int = {}
        self.int_to_note = {}
        self.vocab_size = 0
        
    def parse_midi(self, filepath):
        """Parse MIDI file and extract notes"""
        midi = music21.converter.parse(filepath)
        notes = []
        
        # Parse all notes and chords
        try:
            parts = music21.instrument.partitionByInstrument(midi)
            
            if parts:  # File has instrument parts
                notes_to_parse = parts.parts[0].recurse()
            else:  # File has notes in a flat structure
                notes_to_parse = midi.flat.notes
                
            for element in notes_to_parse:
                if isinstance(element, music21.note.Note):
                    notes.append(str(element.pitch))
                elif isinstance(element, music21.chord.Chord):
                    notes.append('.'.join(str(n) for n in element.normalOrder))
                    
        except Exception as e:
            print(f"Error parsing {filepath}: {str(e)}")
            
        return notes
    
    def create_vocabulary(self, notes_list):
        """Create vocabulary from notes"""
        unique_notes = sorted(set(notes_list))
        self.note_to_int = {note: i for i, note in enumerate(unique_notes)}
        self.int_to_note = {i: note for i, note in enumerate(unique_notes)}
        self.vocab_size = len(unique_notes)
        return unique_notes
    
    def prepare_sequences(self, notes):
        """Prepare input-output sequences for training"""
        network_input = []
        network_output = []
        
        # Create sequences
        for i in range(0, len(notes) - self.sequence_length, 1):
            sequence_in = notes[i:i + self.sequence_length]
            sequence_out = notes[i + self.sequence_length]
            
            network_input.append([self.note_to_int[note] for note in sequence_in])
            network_output.append(self.note_to_int[sequence_out])
            
        # Reshape and normalize
        n_patterns = len(network_input)
        network_input = np.reshape(network_input, (n_patterns, self.sequence_length, 1))
        network_input = network_input / float(self.vocab_size)
        
        # One-hot encode output
        network_output = np.eye(self.vocab_size)[network_output]
        
        return network_input, network_output
    
    def process_dataset(self, data_dir, genre):
        """Process all MIDI files in a directory"""
        all_notes = []
        midi_files = []
        
        # Find all MIDI files
        for root, dirs, files in os.walk(data_dir):
            for file in files:
                if file.endswith('.mid') or file.endswith('.midi'):
                    filepath = os.path.join(root, file)
                    try:
                        notes = self.parse_midi(filepath)
                        if len(notes) > self.sequence_length:
                            all_notes.extend(notes)
                            midi_files.append(filepath)
                            print(f"Processed {file}: {len(notes)} notes")
                    except Exception as e:
                        print(f"Error processing {file}: {str(e)}")
        
        # Create vocabulary and sequences
        self.create_vocabulary(all_notes)
        X, y = self.prepare_sequences(all_notes)
        
        print(f"Total notes: {len(all_notes)}")
        print(f"Vocabulary size: {self.vocab_size}")
        print(f"Training sequences: {len(X)}")
        
        return X, y, midi_files