import 'package:flutter/material.dart';

class ChatSettingsPage extends StatefulWidget {
  final String chatId;
  final String ownerName;
  final String ownerId;

  const ChatSettingsPage({
    super.key,
    required this.chatId,
    required this.ownerName,
    required this.ownerId,
  });

  @override
  State<ChatSettingsPage> createState() => _ChatSettingsPageState();
}

class _ChatSettingsPageState extends State<ChatSettingsPage> {
  bool muteNotifications = false;
  Color bubbleColorMe = Colors.blue;
  Color bubbleColorOther = Colors.grey.shade300;
  Color backgroundColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("إعدادات المحادثة"),
        backgroundColor: Colors.blue[800],
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // معلومات الطرف الآخر
          ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text(widget.ownerName),
            subtitle: Text("ID: ${widget.ownerId}"),
            trailing: Icon(Icons.info_outline),
          ),
          Divider(),

          // كتم الإشعارات
          SwitchListTile(
            title: Text("كتم الإشعارات"),
            value: muteNotifications,
            onChanged: (v) {
              setState(() => muteNotifications = v);
            },
          ),
          Divider(),

          // تغيير لون فقاعاتي
          ListTile(
            title: Text("لون رسائلي"),
            trailing: CircleAvatar(backgroundColor: bubbleColorMe),
            onTap: () {
              setState(() {
                bubbleColorMe = Colors.green;
              });
            },
          ),

          // تغيير لون رسائل الطرف الآخر
          ListTile(
            title: Text("لون رسائل الطرف الآخر"),
            trailing: CircleAvatar(backgroundColor: bubbleColorOther),
            onTap: () {
              setState(() {
                bubbleColorOther = Colors.orange.shade200;
              });
            },
          ),
          Divider(),

          // تغيير خلفية الدردشة
          ListTile(
            title: Text("تغيير خلفية الدردشة"),
            trailing: CircleAvatar(backgroundColor: backgroundColor),
            onTap: () {
              setState(() {
                backgroundColor = Colors.grey.shade100;
              });
            },
          ),
          Divider(),

          // حظر المستخدم
          ListTile(
            leading: Icon(Icons.block, color: Colors.red),
            title: Text("حظر المستخدم", style: TextStyle(color: Colors.red)),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("تم حظر المستخدم")),
              );
            },
          ),
        ],
      ),
    );
  }
}