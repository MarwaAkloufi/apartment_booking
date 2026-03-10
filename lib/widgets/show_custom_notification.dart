import 'package:flutter/material.dart';
import 'package:overlay_support/overlay_support.dart';
/*
void  showCustomNotification({
  required   String  title,
    required String  message,
    required bool isApproved,
  }) {
    showSimpleNotification(
      Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      subtitle: Text(
        message,
        style: const TextStyle(color: Colors.white70),
      ),
      leading: Icon(
        isApproved ? Icons.check_circle : Icons.cancel,
        color: Colors.white,
      ),
      background: isApproved ? Colors.green : Colors.red,
      position: NotificationPosition.top,
      // يطلع من فوق
      duration: const Duration(seconds: 4),
    );
  }

*/

import 'package:flutter/material.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:just_audio/just_audio.dart';

void showCustomNotification({
  required String title,
  required String message,
  required bool isApproved,
}) async {
  // تشغيل الصوت من ملف داخل assets
  final player = AudioPlayer();
  await player.setAsset('assets/sound/notification.mp3'); // أو notification.mp3 حسب الملف عندك
await  player.play();

  // عرض الإشعار
  showSimpleNotification(
    Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    subtitle: Text(
      message,
      style: const TextStyle(color: Colors.white70),
    ),
    leading: Icon(
      isApproved ? Icons.check_circle : Icons.cancel,
      color: Colors.white,
    ),
    background: isApproved ? Colors.green : Colors.red,
    position: NotificationPosition.top,
    duration: const Duration(seconds: 4),
  );
}
