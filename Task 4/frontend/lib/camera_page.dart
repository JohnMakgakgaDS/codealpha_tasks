// ignore_for_file: avoid_print, deprecated_member_use, unnecessary_to_list_in_spreads

import 'dart:convert';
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
  State<VideoStreamPage> createState() => _VideoStreamPageState();
}

class _VideoStreamPageState extends State<VideoStreamPage> {
  late WebSocketChannel? _channel;
  String? _currentFrame;
  bool _isConnected = false;
  final String _serverUrl = 'ws://localhost:5000';
  final List<Map<String, dynamic>> _detections = [];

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

  void _processFrame(Map<String, dynamic> data) {
    final frameData = data['frame'];
    final detectionsData = data['detections'] as List?;
    
    if (frameData != null) {
      if (mounted) {
        setState(() {
          _currentFrame = frameData;
          _detections.clear();
          if (detectionsData != null) {
            _detections.addAll(detectionsData.cast<Map<String, dynamic>>());
          }
        });
      }
    }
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
          child: _currentFrame != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    // Display the video frame
                    Image.memory(
                      base64.decode(_currentFrame!),
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                    // Draw bounding boxes overlay
                    ..._detections.map((detection) {
                      return Positioned(
                        left: (detection['x'] ?? 0).toDouble(),
                        top: (detection['y'] ?? 0).toDouble(),
                        child: Container(
                          width: (detection['width'] ?? 0).toDouble(),
                          height: (detection['height'] ?? 0).toDouble(),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.green,
                              width: 2,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              color: Colors.green.withOpacity(0.8),
                              child: Text(
                                '${detection['label'] ?? 'Unknown'} #${detection['id'] ?? '0'}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ],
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
              'timestamp': DateTime.now().millisecondsSinceEpoch,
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