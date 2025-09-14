// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:email_otp/email_otp.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'water_store_app_screen.dart'; // import your home screen

final supabase = Supabase.instance.client;

class VerifyCodePage extends StatefulWidget {
  final String username;
  final String email;
  final String password;

  const VerifyCodePage({
    super.key,
    required this.username,
    required this.email,
    required this.password,
  });

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  Future<void> _saveUserToSupabase() async {
    final hashedPassword = BCrypt.hashpw(widget.password, BCrypt.gensalt());

    try {
      // insert into supabase
      final response = await supabase
          .from('users')
          .insert({
            'name': widget.username,
            'email': widget.email,
            'password': hashedPassword,
          })
          .select()
          .single();

      // ✅ Save user locally in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', response['id'].toString());
      await prefs.setString('user_name', widget.username);
      await prefs.setString('user_email', widget.email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ User registered successfully!")),
      );

      // Navigate to WaterStoreAppScreen and clear previous routes
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WaterStoreAppScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _verifyOTP() async {
    String code = _controllers.map((c) => c.text).join();
    bool verified = EmailOTP.verifyOTP(otp: code);

    if (verified) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ OTP Verified!")));
      await _saveUserToSupabase();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("❌ Invalid OTP")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(
            "assets/icons/back.png",
            width: 24,
            height: 24,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text("Verify Code"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              "Enter the 6-digit code sent to your email 📩",
              style: TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(6, (index) {
                return SizedBox(
                  width: 45,
                  child: TextField(
                    controller: _controllers[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                    decoration: InputDecoration(
                      counterText: "",
                      filled: true,
                      fillColor: const Color(0xFF2C2C2C),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 5) {
                        FocusScope.of(context).nextFocus();
                      } else if (value.isEmpty && index > 0) {
                        FocusScope.of(context).previousFocus();
                      }
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _verifyOTP,
                child: const Text(
                  "Continue",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
