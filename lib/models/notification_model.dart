// lib/models/notification_model.dart
import 'package:apartment_booking_application/helper/notification_type.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type; // 'message', 'booking_approved', 'booking_modified'
  final String? chatId;
  final String? apartmentId;
  final bool isRead;
  final DateTime timestamp;
  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.chatId,
    this.apartmentId,
    required this.isRead,
    required this.timestamp,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: json['type'] ?? NotificationType.messageNew,
      chatId: json['chatId'],
      apartmentId: json['apartmentId'],
      isRead: json['isRead'] ?? false,
      timestamp: (json['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'chatId': chatId,
      'apartmentId': apartmentId,
      'isRead': isRead,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}