// ignore_for_file: avoid_print, deprecated_member_use

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Object Detection & Tracking',
      theme: ThemeData.dark(),
      home: const VideoStreamPage(),
    );
  }
}

class VideoStreamPage extends StatefulWidget {
  const VideoStreamPage({super.key});

  @override
  State<VideoStreamPage> createState() => VideoStreamPageState();
}

class VideoStreamPageState extends State<VideoStreamPage> {
  late WebSocketChannel? _channel;
  ui.Image? _currentImage;
  bool _isConnected = false;
  final String _serverUrl = 'ws://localhost:5000';
  final List<DetectionBox> _detections = [];

  @override
  void initState() {
    super.initState();
    _connectToServer();
  }

  void _connectToServer() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_serverUrl));
      
      _channel!.stream.listen(
        (message) {
          final data = json.decode(message);
          _processFrame(data);
        },
        onError: (error) {
          print('Error: $error');
          setState(() => _isConnected = false);
        },
        onDone: () {
          print('Connection closed');
          setState(() => _isConnected = false);
        },
      );
      
      setState(() => _isConnected = true);
    } catch (e) {
      print('Failed to connect: $e');
    }
  }

  Future<void> _processFrame(Map<String, dynamic> data) async {
    final frameData = data['frame'];
    final detectionsData = data['detections'] as List?;
    
    if (frameData != null) {
      final bytes = base64.decode(frameData);
      
      // Convert to ui.Image
      final uiImage = await _bytesToImage(Uint8List.fromList(bytes));
      
      // Parse detections
      final List<DetectionBox> detections = [];
      if (detectionsData != null) {
        for (var detection in detectionsData) {
          detections.add(DetectionBox.fromJson(detection));
        }
      }
      
      if (mounted) {
        setState(() {
          _currentImage = uiImage;
          _detections.clear();
          _detections.addAll(detections);
        });
      }
    }
  }

  Future<ui.Image> _bytesToImage(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  @override
  void dispose() {
    _channel?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-time Object Detection'),
        backgroundColor: Colors.green[800],
        actions: [
          IconButton(
            icon: Icon(_isConnected ? Icons.cloud_done : Icons.cloud_off),
            onPressed: () {
              if (!_isConnected) {
                _connectToServer();
              }
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.black,
        child: Center(
          child: _currentImage != null
              ? AspectRatio(
                  aspectRatio: _currentImage!.width / _currentImage!.height,
                  child: CustomPaint(
                    painter: VideoPainter(
                      image: _currentImage!,
                      detections: _detections,
                    ),
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 20),
                    Text(
                      _isConnected 
                        ? 'Waiting for video stream...' 
                        : 'Connecting to server...',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_channel != null) {
            _channel!.sink.add(json.encode({
              'command': 'toggle',
            }));
          }
        },
        icon: const Icon(Icons.play_arrow),
        label: const Text('Start Detection'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

class DetectionBox {
  final String label;
  final String id;
  final double x;
  final double y;
  final double width;
  final double height;
  final Color color;

  DetectionBox({
    required this.label,
    required this.id,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.color = Colors.green,
  });

  factory DetectionBox.fromJson(Map<String, dynamic> json) {
    return DetectionBox(
      label: json['label'] ?? 'Unknown',
      id: json['id']?.toString() ?? '0',
      x: (json['x'] ?? 0).toDouble(),
      y: (json['y'] ?? 0).toDouble(),
      width: (json['width'] ?? 0).toDouble(),
      height: (json['height'] ?? 0).toDouble(),
      color: _getColorFromString(json['label'] ?? 'Unknown'),
    );
  }

  Rect get rect => Rect.fromLTWH(x, y, width, height);

  static Color _getColorFromString(String text) {
    int hash = 0;
    for (int i = 0; i < text.length; i++) {
      hash = text.codeUnitAt(i) + ((hash << 5) - hash);
    }
    return HSLColor.fromAHSL(
      1.0,
      (hash % 360).toDouble(),
      0.7,
      0.5,
    ).toColor();
  }
}

class VideoPainter extends CustomPainter {
  final ui.Image image;
  final List<DetectionBox> detections;

  VideoPainter({
    required this.image,
    required this.detections,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate scaling factors
    final scaleX = size.width / image.width;
    final scaleY = size.height / image.height;

    // Draw the image
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..filterQuality = FilterQuality.medium,
    );

    // Draw bounding boxes
    for (final detection in detections) {
      // Scale the rectangle
      final scaledRect = Rect.fromLTWH(
        detection.x * scaleX,
        detection.y * scaleY,
        detection.width * scaleX,
        detection.height * scaleY,
      );

      // Draw rectangle border
      final rectPaint = Paint()
        ..color = detection.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawRect(scaledRect, rectPaint);

      // Prepare text
      final text = '${detection.label} #${detection.id}';
      final textStyle = TextStyle(
        color: Colors.white,
        fontSize: 12 * scaleX,
        fontWeight: FontWeight.bold,
      );

      final textSpan = TextSpan(text: text, style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      // Draw text background
      final backgroundRect = Rect.fromLTWH(
        scaledRect.left,
        scaledRect.top - textPainter.height - 4,
        textPainter.width + 8,
        textPainter.height + 4,
      );

      final backgroundPaint = Paint()
        ..color = detection.color.withOpacity(0.8);

      canvas.drawRect(backgroundRect, backgroundPaint);

      // Draw text
      textPainter.paint(
        canvas,
        Offset(scaledRect.left + 4, scaledRect.top - textPainter.height - 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}