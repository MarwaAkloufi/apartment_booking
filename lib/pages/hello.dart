// ignore: file_names
import 'package:apartment_booking_application/pages/explore_page.dart';
import 'package:apartment_booking_application/services/auth_service.dart';
import 'package:flutter/material.dart';

import 'welcome.dart';

class Hello extends StatefulWidget {
  const Hello({super.key});

  @override
  State<Hello> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<Hello> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // انتظار لمدة ثانيتين لعرض الشاشة
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    try {
      final isLoggedInLocally = await AuthService.isLoggedInLocally();

      if (mounted) {
        if (isLoggedInLocally) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ExplorePage()),
          );

          _validateTokenInBackground();
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Welcome()),
          );
        }
      }
    } catch (e) {
      print('Auth check error: $e');
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Welcome()),
        );
      }
    }
  }

  // التحقق من صحة التوكن في الخلفية (بدون تأثير على UI)
  void _validateTokenInBackground() async {
    try {
      await AuthService.validateToken();
    } catch (e) {
      print('Background token validation failed: $e');
      // لا نفعل شيء هنا - المستخدم بالفعل في الصفحة الرئيسية
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade700,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.blue.shade900, blurRadius: 15)],
              ),
              child: Icon(Icons.home, size: 50, color: Colors.blue.shade700),
            ),

            const SizedBox(height: 30),

            Text(
              'MWR',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 4,
              ),
            ),

            const SizedBox(height: 8),

            Text('My Wonderful Residence', style: TextStyle(fontSize: 14, color: Colors.white)),

            const SizedBox(height: 30),

            // مؤشر التحميل
            CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
          ],
        ),
      ),
    );
  }
}
