import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/chat_service.dart';
import '../services/user_service2.dart';
import 'chat_page.dart';
class InboxScreen extends StatefulWidget {
  static String id = 'InboxScreen';

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  String _currentUserId = '';
  String _currentUserName = '';
  String _userType = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    print('📱 شاشة جهات الاتصال مفتوحة');
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await UserService2.getCurrentUser();
      setState(() {
        _currentUserId = userData['id'] ?? '';
        _currentUserName = userData['name'] ?? 'مستخدم';
        _userType = userData['role'] ?? 'tenant'; // ✅ تعديل من type إلى role
      });

      print('👤 المستخدم الحالي: $_currentUserName ($_currentUserId)');
      print('🎭 نوع المستخدم: $_userType');
    } catch (e) {
      print('❌ خطأ في تحميل بيانات المستخدم: $e');
    }
  }

  String _formatDate(Timestamp timestamp) {
    final now = DateTime.now();
    final messageTime = timestamp.toDate();
    final difference = now.difference(messageTime);

    if (difference.inDays == 0) {
      return DateFormat('HH:mm').format(messageTime);
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return DateFormat('EEEE').format(messageTime);
    } else {
      return DateFormat('dd/MM/yyyy').format(messageTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUserId.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.blue),
            SizedBox(height: 16),
            Text('جاري تحميل البيانات...'),
          ],
        ),
      );
    }

    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,

          backgroundColor: Colors.blue[800],
          title: Row(
            children: [
              Icon(Icons.chat, color: Colors.white),
              SizedBox(width: 12),
              Text(
                'Chat',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          actions: [
            if (_userType == 'owner')
              IconButton(
                icon: Icon(Icons.apartment, color: Colors.white),
                onPressed: () {
                  // إضافة شاشة شقق المالك لاحقاً
                },
                tooltip: 'شققي',
              ),
            IconButton(
              icon: Icon(Icons.refresh, color: Colors.white),
              onPressed: () {
                setState(() {});
              },
              tooltip: 'تحديث',
            ),
          ],
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
            stream: ChatService.getUserConversations(_currentUserId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.blue),
                      SizedBox(height: 16),
                      Text('جاري تحميل المحادثات...'),
                    ],
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 64, color: Colors.red),
                          SizedBox(height: 16),
                          Text(
                            'حدث خطأ في تحميل المحادثات',
                            style: TextStyle(color: Colors.red),
                          ),
                          SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                    ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 100, color: Colors.grey[300]),
                      SizedBox(height: 20),
                      Text(
                        'لا توجد محادثات',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        _userType == 'owner'
                            ? 'سيتواصل معك المستأجرون هنا'
                            : 'ابدأ محادثة مع مالك شقة',
                        style: TextStyle(color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              final conversations = snapshot.data!;
              print('📱 عرض ${conversations.length} محادثة');

              return ListView.builder(
                padding: EdgeInsets.all(8),
                itemCount: conversations.length,
                itemBuilder: (context, index) {
                  final chat = conversations[index];
                  final lastMessage = chat['lastMessage'] ?? '';
                  final lastMessageTime = chat['lastMessageTime'] as Timestamp?;
                  final otherParticipantId = chat['otherParticipantId'] ?? '';
                  final apartmentTitle = chat['apartmentTitle'] ?? 'شقة';
                  final unreadCount = chat['myUnreadCount'] ?? 0;
                  final lastMessageSenderId = chat['lastMessageSenderId'] ?? '';
                  final participantNames = chat['participantNames'] ?? {};

                  String lastSenderName = chat['lastMessageSender'] ?? '';
                  if (lastMessageSenderId == _currentUserId) {
                    lastSenderName = 'أنت';
                  }

                  return _buildConversationItem(
                    chatId: chat['id'],
                    otherParticipantId: otherParticipantId,
                    apartmentTitle: apartmentTitle,
                    lastMessage: lastMessage,
                    lastMessageTime: lastMessageTime,
                    lastSenderName: lastSenderName,
                    unreadCount: unreadCount,
                    participantNames: participantNames,
                  );
                },
              );
            },
        ),
    );
  }

  Widget _buildConversationItem({
    required String chatId,
    required String otherParticipantId,
    required String apartmentTitle,
    required String lastMessage,
    required Timestamp? lastMessageTime,
    required String lastSenderName,
    required int unreadCount,
    required Map participantNames,
  }) {
    final otherUserName = participantNames[otherParticipantId] ?? 'مستخدم';

    // ألوان التصنيف حسب نوع الشقة
    Color categoryColor = Colors.blue;
    if (apartmentTitle.contains("luxurious")) categoryColor = Colors.purple;
    if (apartmentTitle.contains("economic")) categoryColor = Colors.green;
    if (apartmentTitle.contains("coastal")) categoryColor = Colors.blueAccent;
    if (apartmentTitle.contains("high class")) categoryColor = Colors.black87;

    return Card(
        margin: EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              await ChatService.markMessagesAsRead(chatId, _currentUserId);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatPage(
                    chatId: chatId,
                    currentUserId: _currentUserId,
                    ownerId: otherParticipantId,
                    ownerName: otherUserName,
                    apartmentId: apartmentTitle,
                    apartmentTitle: apartmentTitle,
                    currentUserName: _currentUserName,
                  ),
                ),
              );
            },
            onLongPress: () => _showConversationOptions(chatId),

            child: Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    // صورة المستخدم من assets
                    CircleAvatar(
                      radius: 26,
                      backgroundImage: AssetImage("assets/images/m1.jpg"),
                    ),

                    SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      // الاسم + عدد الرسائل غير المقروءة
                      Row(
                      children: [
                      Expanded(
                      child: Text(
                        otherUserName,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    if (unreadCount > 0)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          unreadCount.toString(),
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                  ],
                ),

                SizedBox(height: 4),

                // التصنيف العقاري
                Row(
                  children: [
                    Icon(Icons.apartment, size: 14, color: categoryColor),
                    SizedBox(width: 4),
                    Text(
                      apartmentTitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: categoryColor,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),

                SizedBox(height: 6),
// الرسالة الأخيرة
                          Row(
                            children: [
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "$lastSenderName: ",
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(
                                        text: lastMessage,
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              if (lastMessageTime != null)
                                Text(
                                  _formatDate(lastMessageTime),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[500],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ),
        ),
    );
  }






  void _showConversationOptions(String chatId) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('حذف المحادثة'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteConversation(chatId);
                },
              ),
              ListTile(
                leading: Icon(Icons.report, color: Colors.orange),
                title: Text('الإبلاغ عن مشكلة'),
                onTap: () {
                  Navigator.pop(context);
                  // إضافة شاشة الإبلاغ لاحقاً
                },
              ),
              ListTile(
                leading: Icon(Icons.block, color: Colors.grey),
                title: Text('حظر المستخدم'),
                onTap: () {
                  Navigator.pop(context);
                  // إضافة خاصية الحظر لاحقاً
                },
              ),
              SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('إلغاء'),
              ),
            ],
          ),
        );
      },
    );
  }

  // تأكيد حذف المحادثة
  void _confirmDeleteConversation(String chatId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('حذف المحادثة'),
        content: Text('هل أنت متأكد من حذف هذه المحادثة؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ChatService.deleteConversation(chatId);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم حذف المحادثة'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('فشل الحذف: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}