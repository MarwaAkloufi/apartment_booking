import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String text;
  final String senderId;
  final String receiverId;
  final String chatId;
  final DateTime timestamp;
  final String senderName;
  final String? apartmentId;

  Message({
    required this.id,
    required this.text,
    required this.senderId,
    required this.receiverId,
    required this.chatId,
    required this.timestamp,
    required this.senderName,
    this.apartmentId,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? '',
      text: json['text'] ?? '',
      senderId: json['senderId'] ?? '',
      receiverId: json['receiverId'] ?? '',
      chatId: json['chatId'] ?? '',
      timestamp: (json['timestamp'] as Timestamp).toDate(),
      senderName: json['senderName'] ?? 'مجهول',
      apartmentId: json['apartmentId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'senderId': senderId,
      'receiverId': receiverId,
      'chatId': chatId,
      'timestamp': Timestamp.fromDate(timestamp),
      'senderName': senderName,
      'apartmentId': apartmentId,
    };
  }
}