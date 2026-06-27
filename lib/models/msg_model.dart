class MsgModel {
  final String id;
  final String sender;
  final String message;
  final String type;
  final DateTime timestamp;

  MsgModel({
    required this.id,
    required this.sender,
    required this.message,
    required this.type,
    required this.timestamp,
  });

  factory MsgModel.fromJson(Map<String, dynamic> json) {
    return MsgModel(
      id: json['id'] ?? '',
      sender: json['sender'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender,
      'message': message,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}