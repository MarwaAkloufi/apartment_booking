import 'package:flutter/material.dart';
import '../helper/notification_type.dart';
import '../services/notification_service.dart';
import '../models/notification_model.dart';



class NotificationsScreen extends StatefulWidget {
  final String userId;
  static String id = 'NotificationsScreen';

  const NotificationsScreen({super.key, required this.userId});
  State<NotificationsScreen> createState() => NotificationScreenState();
}
class NotificationScreenState extends State<NotificationsScreen>  {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[200],

        appBar: AppBar(
          automaticallyImplyLeading: false,

          backgroundColor: Colors.blue[600],
          elevation: 2,
          centerTitle: true,
          title: Text(
            "Notification",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          bottom: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(icon: Icon(Icons.message), text: 'Messaging'),
              Tab(icon: Icon(Icons.calendar_today), text: 'Bookings'),
            ],
          ),
        ),




        body: TabBarView(
          children: [
            _buildNotificationsList(NotificationType.messageNew),
            _buildNotificationsListGroup([
              NotificationType.bookingApproved,
              NotificationType.bookingRejected,
              NotificationType.bookingModificationApproved,
            ]),
          ],
        ),
      ),
    );
  }

  // قائمة نوع واحد
  Widget _buildNotificationsList(String type) {
    return StreamBuilder<List<AppNotification>>(
      stream: NotificationService.getUserNotifications(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('حدث خطأ: ${snapshot.error}'));
        }

        final notifications =
        (snapshot.data ?? []).where((n) => n.type == type).toList();

        if (notifications.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            return _buildNotificationItem(notifications[index]);
          },
        );
      },
    );
  }

  // قائمة مجموعة أنواع
  Widget _buildNotificationsListGroup(List<String> types) {
    return StreamBuilder<List<AppNotification>>(
        stream: NotificationService.getUserNotifications(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('حدث خطأ: ${snapshot.error}'));
          }

          final notifications =
          (snapshot.data ?? []).where((n) => types.contains(n.type)).toList();

          if (notifications.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              return _buildNotificationItem(notifications[index]);
            },
          );
        },
    );
  }

  // بطاقة الإشعار المحسّنة
  Widget _buildNotificationItem(AppNotification notification) {
    IconData icon;
    Color color;

    switch (notification.type) {
      case NotificationType.messageNew:
        icon = Icons.message;
        color = Colors.blue;
        break;
      case NotificationType.bookingApproved:
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case NotificationType.bookingRejected:
        icon = Icons.cancel;
        color = Colors.red;
        break;
      case NotificationType.bookingModificationApproved:
        icon = Icons.edit;
        color = Colors.orange;
        break;
      default:
        icon = Icons.notifications;
        color = Colors.grey;
    }

    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: EdgeInsets.symmetric(vertical: 6),
      color: notification.isRead ? Colors.white : Colors.blue[50],

      child: ListTile(
        contentPadding: EdgeInsets.all(14),

        leading: CircleAvatar(
          radius: 22,
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color, size: 22),
        ),

        title: Text(
          notification.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight:
            notification.isRead ? FontWeight.w500 : FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            notification.body,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
          ),
        ),

        trailing: notification.isRead
            ? null
            : Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
        ),

        onTap: () async {
          if (!notification.isRead) {
            await NotificationService.markAsRead(notification.id);
          }

          if (notification.type == NotificationType.messageNew &&
              notification.chatId != null) {
            // افتحي ChatPage هنا
          }
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.notifications_none, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'لا توجد إشعارات',
            style: TextStyle(color: Colors.grey, fontSize: 18),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    NotificationService.resetUnreadCount(widget.userId);
  }


}






