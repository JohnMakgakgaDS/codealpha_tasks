class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final double? similarityScore;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.similarityScore,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, bool isUser) {
    return ChatMessage(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      text: json['message'] ?? '',
      isUser: isUser,
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      similarityScore: json['similarity']?.toDouble(),
    );
  }
}