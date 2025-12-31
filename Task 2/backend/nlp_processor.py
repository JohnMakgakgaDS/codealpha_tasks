import spacy
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
import re

class FAQProcessor:
    def __init__(self):
        self.nlp = spacy.load("en_core_web_sm")
        self.vectorizer = TfidfVectorizer(stop_words='english')
        self.faq_questions = []
        self.faq_answers = []
        self.faq_vectors = None
        
    def preprocess_text(self, text):
        """Clean and preprocess text"""
        # Convert to lowercase
        text = text.lower()
        # Remove special characters and extra spaces
        text = re.sub(r'[^a-z0-9\s]', '', text)
        # Remove extra whitespace
        text = ' '.join(text.split())
        return text
    
    def tokenize_text(self, text):
        """Tokenize text using spaCy"""
        doc = self.nlp(text)
        tokens = [token.lemma_ for token in doc if not token.is_stop and not token.is_punct]
        return ' '.join(tokens)
    
    def train_faqs(self, faq_data):
        """Train the FAQ system with questions and answers"""
        self.faq_questions = [item['question'] for item in faq_data]
        self.faq_answers = [item['answer'] for item in faq_data]
        
        # Preprocess and tokenize questions
        processed_questions = []
        for question in self.faq_questions:
            processed = self.preprocess_text(question)
            tokenized = self.tokenize_text(processed)
            processed_questions.append(tokenized)
        
        # Create TF-IDF vectors
        self.faq_vectors = self.vectorizer.fit_transform(processed_questions)
    
    def find_best_match(self, user_question, threshold=0.3):
        """Find the best matching FAQ for a user question"""
        # Preprocess user question
        processed_question = self.preprocess_text(user_question)
        tokenized_question = self.tokenize_text(processed_question)
        
        # Vectorize user question
        user_vector = self.vectorizer.transform([tokenized_question])
        
        # Calculate cosine similarity
        similarities = cosine_similarity(user_vector, self.faq_vectors)
        
        # Get best match
        best_match_idx = np.argmax(similarities)
        best_similarity = similarities[0][best_match_idx]
        
        if best_similarity >= threshold:
            return {
                'question': self.faq_questions[best_match_idx],
                'answer': self.faq_answers[best_match_idx],
                'similarity': float(best_similarity),
                'matched': True
            }
        else:
            return {
                'answer': "I'm sorry, I couldn't find a good match for your question. Please try rephrasing or contact customer support for more specific queries.",
                'similarity': float(best_similarity),
                'matched': False
            }