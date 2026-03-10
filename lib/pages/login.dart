import 'package:apartment_booking_application/pages/explore_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/login/login_cubit.dart';
import '../cubits/login/login_state.dart';
import '../cubits/login_otp/login_otp_cubit.dart';
import '../cubits/login_otp/login_otp_state.dart';
import '../profile/sign_up_screen.dart';
import '../widgets/snack_bar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  String? phone;
  String? otp;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.lightBlue),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: BlocBuilder<LoginCubit, LoginState>(
            builder: (context, state) {
              // return BlocBuilder<LoginCubit, LoginState>(
              //     builder: (context, state) {
              if (state is LoginSuccess) {
                return Column(
                  children: [
                    _buildInputField(
                      onChanged: (value) {
                        otp = value;
                      },
                      label: 'Verification Code',
                      controller: _codeController,
                      hintText: 'Enter 6-digit code',
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      prefixIcon: Icons.sms,
                    ),

                    const SizedBox(height: 8),

                    // Note
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.blue.shade100),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Enter the verification code you received',
                              style: TextStyle(
                                color: Colors.blue.shade800,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    BlocConsumer<LoginOtpCubit, LoginOtpState>(
                      listener: (context, state) {
                        if (state is LoginOtpFailure) {
                          showErrorMessage(state.errMessage, context);
                        } else if (state is LoginOtpSuccess) {
                          // حفظ بيانات المستخدم محلياً
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return ExplorePage();
                              },
                            ),
                          );
                          showSuccessMessage('Your account is verified', context);
                        }
                      },
                      builder: (context, state) {
                        if (state is LoginOtpLoading) {
                          return Center(child: CircularProgressIndicator());
                        }
                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.shade100,
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.lightBlue,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () {
                                context.read<LoginOtpCubit>().login(phone: phone!, otp: otp!);
                                // if (otp == null || otp!.length < 6) {
                                //   showErrorMessage(
                                //     'Verification code must be 6 digits',
                                //     context,
                                //   );
                                // } else {  }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                child: const Center(
                                  child: Text(
                                    'Login',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              } else if (state is LoginLoading) {
                return Center(child: CircularProgressIndicator());
              } else if (state is LoginFailure) {
                return Center(child: Text(state.errMessage));
              }
              return Column(
                children: <Widget>[
                  const SizedBox(height: 40),
                  // Logo/Header
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue.shade50,
                      border: Border.all(color: Colors.lightBlue.shade100, width: 2),
                    ),
                    child: const Icon(Icons.lock_outline, size: 50, color: Colors.lightBlue),
                  ),

                  const SizedBox(height: 30),

                  // Title
                  const Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,

                      color: Colors.blue,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Subtitle
                  const Text(
                    'Login to your account',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.lightBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Phone Number Input
                  _buildInputField(
                    onChanged: (value) {
                      phone = value;
                    },
                    label: 'Phone Number',
                    controller: _phoneController,
                    hintText: 'Enter your phone number',
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone,
                  ),

                  const SizedBox(height: 20),
                  // Send Code Button
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.shade100,
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.lightBlue,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () async {
                          if (phone == null) {
                            showErrorMessage('phone number is required', context);
                          } else {
                            context.read<LoginCubit>().login(phone: phone!);
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: const Center(
                            child: Text(
                              'Send Code',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Sign Up Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SignUpScreen()),
                          );
                        },
                        child: const Text(
                          "Sign Up",
                          style: TextStyle(
                            color: Colors.lightBlue,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
              // },
              // );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    void Function(String)? onChanged,
    required TextEditingController controller,
    required String hintText,
    required TextInputType keyboardType,
    bool obscureText = false,
    required IconData prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.blue),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.lightBlue.shade200, width: 1.5),
            boxShadow: [
              BoxShadow(color: Colors.blue.shade50, blurRadius: 4, offset: const Offset(0, 2)),
            ],
          ),
          child: TextField(
            onChanged: onChanged,
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            style: const TextStyle(fontSize: 15, color: Colors.black87),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              hintText: hintText,
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
              border: InputBorder.none,
              prefixIcon: Icon(prefixIcon, color: Colors.lightBlue, size: 22),
              suffixIcon:
                  obscureText
                      ? const Icon(Icons.visibility_off, color: Colors.grey, size: 20)
                      : null,
            ),
          ),
        ),
      ],
    );
  }
}
