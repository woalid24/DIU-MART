import 'package:hive/hive.dart';

part 'chat_model.g.dart';

@HiveType(typeId: 1)
class ChatModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final List<String> participants;
  @HiveField(2)
  final String lastMessage;
  @HiveField(3)
  final DateTime timestamp;
  @HiveField(4)
  final String productId;
  @HiveField(5)
  final String senderId;

  ChatModel({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.timestamp,
    required this.productId,
    required this.senderId,
  });

  factory ChatModel.fromMap(Map<String, dynamic> map, String id) {
    return ChatModel(
      id: id,
      participants: List<String>.from(map['participants'] ?? []),
      lastMessage: map['lastMessage'] ?? '',
      timestamp: DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now(),
      productId: map['productId'] ?? '',
      senderId: map['senderId'] ?? '',
    );
  }
}
