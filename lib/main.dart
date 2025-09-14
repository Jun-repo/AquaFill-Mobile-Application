import 'package:aqua_fill/water_store_app_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:email_otp/email_otp.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'sign_in_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://cnqahdbvgxcmpryzxcle.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNucWFoZGJ2Z3hjbXByeXp4Y2xlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU2NjEyNDcsImV4cCI6MjA3MTIzNzI0N30.pEQLd9nZCUu1hSmySt4Wz5cqmSvVVBRCvDzz-BU5Jd4',
  );

  // check local login state
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getString('user_id');

  runApp(
    StoreApp(
      initialScreen: userId != null
          ? const WaterStoreAppScreen()
          : const SignInPage(),
    ),
  );

  // configure email otp
  EmailOTP.config(
    appName: 'AquaFill',
    otpType: OTPType.numeric,
    otpLength: 6,
    emailTheme: EmailTheme.v5,
  );

  EmailOTP.setSMTP(
    host: 'smtp.gmail.com',
    emailPort: EmailPort.port587,
    secureType: SecureType.tls,
    username: 'capstoneprojects4client@gmail.com',
    password: 'zczsmwwwmwqsjmpg',
  );

  EmailOTP.setTemplate(
    template: '''
      <div style="background-color: #f4f4f4; padding: 20px; font-family: Arial, sans-serif;">
        <div style="background-color: #fff; padding: 20px; border-radius: 10px; box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);">
          <h1 style="color: #333;">{{appName}}</h1>
          <p style="color: #333;">Your OTP is <strong>{{otp}}</strong></p>
          <p style="color: #333;">This OTP is valid for 5 minutes.</p>
          <p style="color: #333;">Thank you for using our service.</p>
        </div>
      </div>
    ''',
  );
}

class StoreApp extends StatelessWidget {
  final Widget initialScreen;
  const StoreApp({super.key, required this.initialScreen});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      builder: EasyLoading.init(),
      debugShowCheckedModeBanner: false,
      home: initialScreen,
    );
  }
}
