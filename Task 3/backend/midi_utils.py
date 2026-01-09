import mido
from mido import MidiFile, MidiTrack, Message, MetaMessage
import pretty_midi
from scipy.io import wavfile
import numpy as np

def convert_to_midi(notes, instrument='piano', tempo=120):
    """Convert note sequence to MIDI format"""
    # Map instrument names to MIDI program numbers
    instrument_map = {
        'piano': 0,
        'guitar': 24,
        'strings': 48,
        'flute': 73,
        'violin': 40
    }
    
    # Create MIDI file
    midi = MidiFile()
    track = MidiTrack()
    midi.tracks.append(track)
    
    # Set tempo
    track.append(MetaMessage('set_tempo', tempo=mido.bpm2tempo(tempo)))
    
    # Set instrument
    program = instrument_map.get(instrument, 0)
    track.append(Message('program_change', program=program, time=0))
    
    # Convert notes to MIDI messages
    time = 0
    for note in notes:
        if '.' in note:  # Chord
            chord_notes = note.split('.')
            # Start all notes at same time
            for n in chord_notes:
                midi_note = note_name_to_number(n)
                track.append(Message('note_on', note=midi_note, velocity=64, time=time))
                time = 0  # Only first note has time delta
            
            # End all notes after duration
            for n in chord_notes:
                midi_note = note_name_to_number(n)
                track.append(Message('note_off', note=midi_note, velocity=64, time=120))
        else:  # Single note
            midi_note = note_name_to_number(note)
            track.append(Message('note_on', note=midi_note, velocity=64, time=time))
            track.append(Message('note_off', note=midi_note, velocity=64, time=120))
            time = 0  # Reset time for next note
    
    return midi

def note_name_to_number(note_name):
    """Convert note name to MIDI number"""
    # Simple mapping - in production, use proper music theory library
    note_map = {
        'C': 60, 'C#': 61, 'D': 62, 'D#': 63,
        'E': 64, 'F': 65, 'F#': 66, 'G': 67,
        'G#': 68, 'A': 69, 'A#': 70, 'B': 71
    }
    
    # Extract base note and octave
    import re
    match = re.match(r'([A-G]#?)(-?\d+)', note_name)
    if match:
        note, octave = match.groups()
        base_note = note_map.get(note, 60)
        return base_note + (int(octave) - 4) * 12
    
    return 60  # Default to middle C

def save_midi_file(midi_data, filepath):
    """Save MIDI data to file"""
    midi_data.save(filepath)

def convert_midi_to_audio(midi_path, audio_path, sample_rate=44100):
    """Convert MIDI to WAV audio using pretty_midi"""
    try:
        # Load MIDI file
        midi_data = pretty_midi.PrettyMIDI(midi_path)
        
        # Synthesize audio
        audio_data = midi_data.synthesize(fs=sample_rate)
        
        # Normalize audio
        audio_data = audio_data / np.max(np.abs(audio_data))
        
        # Convert to 16-bit PCM
        audio_data = np.int16(audio_data * 32767)
        
        # Save as WAV
        wavfile.write(audio_path, sample_rate, audio_data)
        
        return True
    except Exception as e:
        print(f"Error converting MIDI to audio: {str(e)}")
        return False