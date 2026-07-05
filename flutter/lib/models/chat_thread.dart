class ChatThread {
  final String id;
  final List<String> participants;
  final DateTime createdAt;

  ChatThread({
    required this.id,
    required this.participants,
    required this.createdAt,
  });

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    return ChatThread(
      id: json['id'] ?? '',
      participants: List<String>.from(json['participants'] ?? []),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }
}
