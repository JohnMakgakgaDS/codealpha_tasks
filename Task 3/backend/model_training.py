import tensorflow as tf
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import LSTM, Dense, Dropout, BatchNormalization
from tensorflow.keras.callbacks import ModelCheckpoint, EarlyStopping
import numpy as np
import os

class MusicModel:
    def __init__(self, vocab_size, sequence_length=100):
        self.vocab_size = vocab_size
        self.sequence_length = sequence_length
        self.model = self.build_model()
        
    def build_model(self):
        """Build LSTM model for music generation"""
        model = Sequential([
            LSTM(256, input_shape=(self.sequence_length, 1), 
                 return_sequences=True),
            Dropout(0.3),
            BatchNormalization(),
            
            LSTM(256, return_sequences=True),
            Dropout(0.3),
            BatchNormalization(),
            
            LSTM(128),
            Dropout(0.3),
            BatchNormalization(),
            
            Dense(128, activation='relu'),
            Dropout(0.3),
            
            Dense(self.vocab_size, activation='softmax')
        ])
        
        model.compile(
            loss='categorical_crossentropy',
            optimizer='adam',
            metrics=['accuracy']
        )
        
        return model
    
    def train(self, X_train, y_train, epochs=50, batch_size=64, validation_split=0.2):
        """Train the model"""
        # Create callbacks
        checkpoint = ModelCheckpoint(
            'models/best_model.h5',
            monitor='val_loss',
            save_best_only=True,
            mode='min'
        )
        
        early_stop = EarlyStopping(
            monitor='val_loss',
            patience=10,
            restore_best_weights=True
        )
        
        # Train model
        history = self.model.fit(
            X_train, y_train,
            epochs=epochs,
            batch_size=batch_size,
            validation_split=validation_split,
            callbacks=[checkpoint, early_stop]
        )
        
        return history
    
    def save_model(self, filepath):
        """Save model to file"""
        self.model.save(filepath)
        
    def load_model(self, filepath):
        """Load model from file"""
        self.model = tf.keras.models.load_model(filepath)