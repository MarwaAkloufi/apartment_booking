import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;

class CardContainer extends StatelessWidget {
  final IconData icon;
  final String label;
  final String routeName;
  final bool isSelected;
  final int? notificationCount; // 👈 جديد - عدد الإشعارات
  final VoidCallback? onTap;    // 👈 جديد - دالة عند الضغط

  const CardContainer({
    required this.icon,
    required this.label,
    required this.routeName,
    this.isSelected = false,
    this.notificationCount,     // 👈 جديد
    this.onTap,                // 👈 جديد
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // بناء الـ Icon الأساسي
    Widget iconWidget = Icon(
      icon,
      size: 32,
      color: isSelected ? Colors.blue : Colors.black,
    );

    // إذا كان في إشعارات، نضيف Badge
    if (notificationCount != null && notificationCount! > 0) {
      iconWidget = badges.Badge(
        badgeContent: Text(
          notificationCount! > 9 ? '9+' : notificationCount!.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        badgeStyle: badges.BadgeStyle(
          badgeColor: Colors.red,
          padding: EdgeInsets.all(5),
          borderSide: BorderSide(color: Colors.white, width: 1.5),
        ),
        position: badges.BadgePosition.topEnd(top: -8, end: -12),
        child: iconWidget,
      );
    }

    return GestureDetector(
      onTap: onTap ?? () {
        if (routeName.isNotEmpty) {
          Navigator.pushNamed(context, routeName);
        }
      },
      child: Container(
        width: 70,
        height: 70,
        padding: EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[100] : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: Colors.blue, width: 2)
              : null,
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: Colors.blue.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget, // 👈 هنا الـ Icon مع أو بدون Badge
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.blue : Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}






