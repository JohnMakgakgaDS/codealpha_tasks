from flask import Flask, request, jsonify
from flask_cors import CORS
from faq_data import FAQS
from nlp_processor import FAQProcessor
import json

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes

# Initialize FAQ processor
faq_processor = FAQProcessor()
faq_processor.train_faqs(FAQS)

@app.route('/')
def home():
    return jsonify({
        'message': 'FAQ Chatbot API',
        'endpoints': {
            '/chat': 'POST - Send a question',
            '/faqs': 'GET - Get all FAQs',
            '/health': 'GET - Health check'
        }
    })

@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({'status': 'healthy'}), 200

@app.route('/faqs', methods=['GET'])
def get_faqs():
    """Get all FAQ questions and answers"""
    return jsonify({
        'faqs': FAQS,
        'count': len(FAQS)
    }), 200

@app.route('/chat', methods=['POST'])
def chat():
    """Handle chat messages"""
    try:
        data = request.get_json()
        user_message = data.get('message', '').strip()
        
        if not user_message:
            return jsonify({
                'error': 'Message cannot be empty'
            }), 400
        
        # Get response from FAQ processor
        response = faq_processor.find_best_match(user_message)
        
        return jsonify({
            'user_message': user_message,
            'response': response['answer'],
            'original_question': response.get('question', ''),
            'similarity': response['similarity'],
            'matched': response['matched'],
            'timestamp': '2024-01-01T00:00:00Z'  # In production, use actual timestamp
        }), 200
        
    except Exception as e:
        return jsonify({
            'error': str(e)
        }), 500

@app.route('/chat/history', methods=['POST'])
def save_chat_history():
    """Save chat history (optional)"""
    try:
        data = request.get_json()
        # In a real app, save to database
        print(f"Chat history received: {json.dumps(data, indent=2)}")
        
        return jsonify({
            'message': 'Chat history saved successfully',
            'saved': True
        }), 200
        
    except Exception as e:
        return jsonify({
            'error': str(e)
        }), 500

if __name__ == '__main__':
    app.run(debug=True, port=5000, host='0.0.0.0')