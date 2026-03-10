import 'package:apartment_booking_application/pages/welcome.dart';
import 'package:apartment_booking_application/services/auth_service.dart';
import 'package:flutter/material.dart';

import '../core/app_user.dart';
import '../models/user_model.dart';
import 'identity_view_secreen.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});
  static String id = "UserProfileScreen";
  @override
  Widget build(BuildContext context) {
    final UserModel? user = AppUser.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('User Profile'), backgroundColor: Colors.blueAccent),
      body:
          user == null
              ? const Center(child: Text("No user data yet ", style: TextStyle(fontSize: 18)))
              : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Profile Image
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                            color: Colors.black.withOpacity(0.2),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 55,
                        backgroundImage:
                            user.profileImage != null ? FileImage(user.profileImage!) : null,
                        child:
                            user.profileImage == null
                                ? const Icon(Icons.person, size: 65, color: Colors.blueAccent)
                                : null,
                      ),
                    ),

                    const SizedBox(height: 15),
                    // Name
                    Text(
                      "${user.firstName ?? ''} ${user.lastName ?? ''}",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Birth date
                    Text(
                      user.birthDate ?? "No birth date",
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),

                    const SizedBox(height: 20),
                    const Divider(thickness: 1),
                    const SizedBox(height: 20),

                    // Documents
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => IdentityViewScreen(idImage: user.idImage),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.file_present, color: Colors.blueAccent, size: 28),
                            SizedBox(width: 15),
                            Expanded(
                              child: Text(
                                "Documents",
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.blueAccent,
                                ),
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, color: Colors.blueAccent, size: 18),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Logout Button
                    GestureDetector(
                      onTap: () async {
                        // عرض تأكيد تسجيل الخروج
                        final shouldLogout = await showDialog<bool>(
                          context: context,
                          builder:
                              (context) => AlertDialog(
                                title: const Text('تسجيل الخروج'),
                                content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('إلغاء'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('تسجيل الخروج'),
                                  ),
                                ],
                              ),
                        );

                        if (shouldLogout == true) {
                          // تسجيل الخروج
                          await AuthService.logout();

                          // الانتقال لصفحة الترحيب
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const Welcome()),
                              (route) => false,
                            );
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.logout, color: Colors.red, size: 28),
                            SizedBox(width: 15),
                            Expanded(
                              child: Text(
                                "تسجيل الخروج",
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, color: Colors.red, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
