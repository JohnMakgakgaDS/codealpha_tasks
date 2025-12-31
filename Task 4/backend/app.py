import cv2
import numpy as np
import base64
import eventlet
import socketio
from flask import Flask, render_template
from ultralytics import YOLO
from deep_sort_realtime.deepsort_tracker import DeepSort

# Initialize Flask and Socket.IO
sio = socketio.Server(cors_allowed_origins='*', async_mode='eventlet')
app = Flask(__name__)
app.wsgi_app = socketio.WSGIApp(sio, app.wsgi_app)

# Initialize YOLO model
model = YOLO('yolov8n.pt')  # Using YOLOv8 nano model

# Initialize Deep SORT tracker
tracker = DeepSort(max_age=30, n_init=3)

# Video source (0 for webcam, or file path)
video_source = 0
cap = cv2.VideoCapture(video_source)

# Object classes for COCO dataset
CLASSES = [
    'person', 'bicycle', 'car', 'motorcycle', 'airplane', 'bus', 'train', 'truck', 'boat',
    'traffic light', 'fire hydrant', 'stop sign', 'parking meter', 'bench', 'bird', 'cat',
    'dog', 'horse', 'sheep', 'cow', 'elephant', 'bear', 'zebra', 'giraffe', 'backpack',
    'umbrella', 'handbag', 'tie', 'suitcase', 'frisbee', 'skis', 'snowboard', 'sports ball',
    'kite', 'baseball bat', 'baseball glove', 'skateboard', 'surfboard', 'tennis racket',
    'bottle', 'wine glass', 'cup', 'fork', 'knife', 'spoon', 'bowl', 'banana', 'apple',
    'sandwich', 'orange', 'broccoli', 'carrot', 'hot dog', 'pizza', 'donut', 'cake',
    'chair', 'couch', 'potted plant', 'bed', 'dining table', 'toilet', 'tv', 'laptop',
    'mouse', 'remote', 'keyboard', 'cell phone', 'microwave', 'oven', 'toaster', 'sink',
    'refrigerator', 'book', 'clock', 'vase', 'scissors', 'teddy bear', 'hair drier',
    'toothbrush'
]

# Colors for different classes
COLORS = np.random.randint(0, 255, size=(len(CLASSES), 3), dtype=np.uint8)

def process_frame(frame):
    """Process frame with YOLO and Deep SORT"""
    # Run YOLO detection
    results = model(frame, verbose=False)[0]
    
    # Extract detections
    detections = []
    confidences = []
    class_ids = []
    
    for result in results.boxes:
        x1, y1, x2, y2 = result.xyxy[0].cpu().numpy()
        confidence = result.conf[0].cpu().numpy()
        class_id = int(result.cls[0].cpu().numpy())
        
        detections.append([x1, y1, x2, y2])
        confidences.append(float(confidence))
        class_ids.append(class_id)
    
    # Convert to numpy arrays
    if len(detections) > 0:
        detections = np.array(detections)
        confidences = np.array(confidences)
        class_ids = np.array(class_ids)
        
        # Update tracker with detections
        tracks = tracker.update_tracks(detections, confidences, class_ids, frame)
    else:
        tracks = []
    
    # Draw bounding boxes and IDs
    for track in tracks:
        if not track.is_confirmed():
            continue
            
        track_id = track.track_id
        ltrb = track.to_ltrb()
        
        x1, y1, x2, y2 = map(int, ltrb)
        class_id = track.det_class
        
        color = COLORS[class_id].tolist()
        label = f"{CLASSES[class_id]} ID:{track_id}"
        
        # Draw rectangle
        cv2.rectangle(frame, (x1, y1), (x2, y2), color, 2)
        
        # Draw label background
        label_size = cv2.getTextSize(label, cv2.FONT_HERSHEY_SIMPLEX, 0.5, 2)[0]
        cv2.rectangle(frame, (x1, y1 - label_size[1] - 10), 
                     (x1 + label_size[0], y1), color, -1)
        
        # Draw label text
        cv2.putText(frame, label, (x1, y1 - 5),
                   cv2.FONT_HERSHEY_SIMPLEX, 0.5, (255, 255, 255), 2)
    
    return frame

@sio.event
def connect(sid, environ):
    print(f'Client connected: {sid}')
    sio.start_background_task(video_stream, sid)

@sio.event
def disconnect(sid):
    print(f'Client disconnected: {sid}')

def video_stream(sid):
    """Stream processed video frames to client"""
    while cap.isOpened():
        ret, frame = cap.read()
        if not ret:
            break
        
        # Process frame
        processed_frame = process_frame(frame)
        
        # Encode frame to JPEG
        ret, buffer = cv2.imencode('.jpg', processed_frame, 
                                  [cv2.IMWRITE_JPEG_QUALITY, 70])
        
        if ret:
            # Convert to base64
            frame_data = base64.b64encode(buffer).decode('utf-8')
            
            # Send frame to client
            sio.emit('video_frame', {
                'frame': frame_data,
                'width': frame.shape[1],
                'height': frame.shape[0]
            }, room=sid)
        
        eventlet.sleep(0.033)  # ~30 FPS

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/start', methods=['POST'])
def start_detection():
    return {'status': 'Detection started'}

@app.route('/stop', methods=['POST'])
def stop_detection():
    return {'status': 'Detection stopped'}

if __name__ == '__main__':
    print("Starting server on http://localhost:5000")
    eventlet.wsgi.server(eventlet.listen(('0.0.0.0', 5000)), app)