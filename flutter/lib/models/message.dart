class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final String? serializedMessage;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    this.serializedMessage,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? json['messageId'] ?? '',
      chatId: json['chatId'] ?? json['chat_id'] ?? '',
      senderId: json['senderId'] ?? json['sender_id'] ?? json['fromUser'] ?? json['from_user'] ?? '',
      content: json['content'] ?? json['payload'] ?? '',
      serializedMessage: json['serializedMessage'] ?? json['serialized_message'] ?? json['payload'],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'].toString())
          : json['createdAt'] != null
              ? DateTime.parse(json['createdAt'].toString())
              : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'fromUser': senderId,
      'toUser': null,
      'content': content,
      'serializedMessage': serializedMessage,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
