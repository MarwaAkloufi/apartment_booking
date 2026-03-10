import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/chat_service.dart';
import 'package:intl/intl.dart';
import 'chat_settings_page.dart';

class ChatPage extends StatefulWidget {
  final String chatId;
  final String currentUserId;
  final String ownerId;
  final String ownerName;
  final String apartmentId;
  final String apartmentTitle;
  final String currentUserName;

  const ChatPage({
    super.key,
    required this.chatId,
    required this.currentUserId,
    required this.ownerId,
    required this.ownerName,
    required this.apartmentId,
    required this.apartmentTitle,
    required this.currentUserName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // تحديث اسم المالك داخل participantNames
    FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .update({
      'participantNames.${widget.ownerId}': widget.ownerName,
    });

    ChatService.markMessagesAsRead(widget.chatId, widget.currentUserId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    await ChatService.sendMessage(
      chatId: widget.chatId,
      text: text,
      receiverId: widget.ownerId,
      apartmentId: widget.apartmentId,
      apartmentTitle: widget.apartmentTitle,
    );

    _messageController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showChatOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.settings, color: Colors.blue),
                title: Text("إعدادات المحادثة"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatSettingsPage(
                        chatId: widget.chatId,
                        ownerName: widget.ownerName,
                        ownerId: widget.ownerId,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text("حذف المحادثة"),
                onTap: () async {
                  Navigator.pop(context);
                  await ChatService.deleteConversation(widget.chatId);
                  Navigator.pop(context);
                },
              ),
              SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("إلغاء"),
              )
            ],
          ),
        );
      },
    );
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(date.year, date.month, date.day);

    if (msgDay == today) return "Today";
    if (msgDay == today.subtract(Duration(days: 1))) return "Yesterday";
    return DateFormat('EEEE, MMM d, yyyy').format(date);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[800],
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.ownerName,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(widget.apartmentTitle,
                style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.white),
            onPressed: _showChatOptions,
          )
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: ChatService.getChatMessages(widget.chatId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!;
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                List<Widget> messageWidgets = [];
                DateTime? lastDate;

                for (var msg in messages) {
                  final time = (msg['timestamp'] as Timestamp?)?.toDate();
                  final isMe = msg['senderId'] == widget.currentUserId;

                  // فاصل التاريخ
                  if (time != null &&
                      (lastDate == null ||
                          time.day != lastDate!.day ||
                          time.month != lastDate!.month ||
                          time.year != lastDate!.year)) {
                    messageWidgets.add(
                      Center(
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 10),
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _formatDateHeader(time),
                            style: TextStyle(color: Colors.grey[600],fontSize: 12),
                          ),
                        ),
                      ),
                    );
                    lastDate = time;
                  }

                  messageWidgets.add(_buildMessageBubble(
                    text: msg['text'],
                    time: time,
                    isMe: isMe,
                  ));
                }

                return ListView(
                  controller: _scrollController,
                  padding: EdgeInsets.all(12),
                  children: messageWidgets,
                );
              },
            ),
          ),

          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({
    required String text,
    required DateTime? time,
    required bool isMe,
  }) {
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,

      children: [
    SizedBox(width: 8),
    Flexible(
    child: Container(
    margin: EdgeInsets.symmetric(vertical: 6),
    padding: EdgeInsets.all(12),
      constraints: BoxConstraints(maxWidth: 260),
      decoration: BoxDecoration(
        color: isMe ? Colors.blue[700] : Colors.grey[200],
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(14),
          topRight: Radius.circular(14),
          bottomLeft: isMe ? Radius.circular(14) : Radius.circular(0),
          bottomRight: isMe ? Radius.circular(0) : Radius.circular(14),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(
              color: isMe ? Colors.white : Colors.black,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 4),
          Text(
            time != null
                ? "${time.hour}:${time.minute.toString().padLeft(2, '0')}"
                : "",
            style: TextStyle(
              fontSize: 10,
              color: isMe ? Colors.white70 : Colors.grey[600],
            ),
          ),
        ],
      ),
    ),
    ),
        ///////////////////////
        SizedBox(width: 8),

        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.blue[200],
          child: Icon(Icons.person, size: 18, color: Colors.blue),
        ),


      ],
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: "اكتب رسالة...",
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.blue[800],
            child: IconButton(
              icon: Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),


        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}