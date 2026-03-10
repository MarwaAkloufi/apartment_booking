import 'package:apartment_booking_application/profile/user_daitalis.dart';
import 'package:flutter/material.dart';

import '../services/user_services.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  bool _isCodeSent = false;
  int? pendingUserId;
  String? tempToken;

  void _sendCode() async {
    String phone = _phoneController.text.trim();
    if (phone.isEmpty) return _showErrorDialog('Please enter your phone number');
    if (!_containsDigits(phone)) return _showErrorDialog('Please enter a valid phone number');
    setState(() => _isLoading = true);
    final id = await UserServices.signupPhone(phone);
    setState(() => _isLoading = false);
    if (id != null) {
      pendingUserId = id;
      setState(() => _isCodeSent = true);
    } else {
      _showErrorDialog('Failed to send verification code');
    }
  }

  void _submitCode() async {
    if (_codeController.text.trim().isEmpty) {
      return _showErrorDialog('Please enter verification code');
    }
    setState(() => _isLoading = true);
    final token = await UserServices.verifyOtp(
      pendingUserId: pendingUserId!,
      otp: _codeController.text.trim(),
    );
    setState(() => _isLoading = false);
    if (token != null) {
      tempToken = token;
      _showUserTypeSelection();
    } else {
      _showErrorDialog('Invalid verification code');
    }
  }

  bool _containsDigits(String text) => RegExp(r'\d').hasMatch(text);

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))
        ],
      ),
    );
  }

  void _showUserTypeSelection() {
    String? selectedUserType;
    showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        isScrollControlled: true,
        builder: (context) => StatefulBuilder(
            builder: (context, setModalState) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    const SizedBox(height: 10),
                const Text(
                  'Select Your Role',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
                const SizedBox(height: 20),
                // Owner
                InkWell(
                  onTap: () => setModalState(() => selectedUserType = 'owner'),
                  child: _roleOption('I am Owner', Icons.person_outline, selectedUserType == 'owner'),
                ),
                const SizedBox(height: 15),
                      // Renter
                      InkWell(
                        onTap: () => setModalState(() => selectedUserType = 'renter'),
                        child: _roleOption('I am Renter', Icons.home_outlined, selectedUserType == 'renter'),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: selectedUserType == null
                            ? null
                            : () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UserDaitalis(
                                tempToken: tempToken!,
                                role: selectedUserType!,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                        child: const Text('Go to Data Screen'),
                      ),
                      const SizedBox(height: 10),
                    ],
                ),
              );
            },
        ),
    );
  }
  Widget _roleOption(String title, IconData icon, bool isSelected) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isSelected ? Colors.blue : Colors.grey[300]!, width: 1.5),
      ),
      padding: const EdgeInsets.all(15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [Icon(icon, color: Colors.blue), const SizedBox(width: 10), Text(title)]),
          if (isSelected) const Icon(Icons.check_circle, color: Colors.blue),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.lightBlue),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.blue))
            : SingleChildScrollView(
            child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                    children: [
                    const SizedBox(height: 40),
                const Center(
                  child: Text(
                    'Create your own account',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ),
                const SizedBox(height: 40),
                // Phone input
                _buildPhoneInput(),
                if (!_isCodeSent) const SizedBox(height: 15),
        if (!_isCodeSent)
    ElevatedButton(
        onPressed: _sendCode,
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            minimumSize: const Size(200, 50),
            shape: RoundedRectangleBorder(borderRadius:
            BorderRadius.circular(10)),
        ),
      child: const Text('Send Verification Code'),
    ),
                      // OTP input
                      if (_isCodeSent) ...[
                        const SizedBox(height: 30),
                        _buildOtpInput(),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _submitCode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(200, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Verify Code'),
                        ),
                      ],
                    ],
                ),
            ),
        ),
    );
  }

  Widget _buildPhoneInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 10, bottom: 8),
          child: Text(
            'Phone Number',
            style: TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.blue, width: 1.5)),
          child: TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 18),
              border: InputBorder.none,
              hintText: 'Enter your phone number',
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 10, bottom: 8),
          child: Text(
            'Verification Code',
            style: TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.blue, width: 1.5)),
          child: TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 18),
              border: InputBorder.none,
              hintText: 'Enter verification code',
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }
}