import 'package:flutter/material.dart';
import 'utils/theme.dart';
import 'screens/common/login_screen.dart';
import 'screens/common/signup_screen.dart';
import 'screens/common/patient_navbar.dart';
import 'screens/common/doctor_navbar.dart';
import 'consultation/video_call_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PatientCareApp());
}

class PatientCareApp extends StatelessWidget {
  const PatientCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PatientCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/patient_home': (context) => const PatientNavbar(),
        '/doctor_home': (context) => const DoctorNavbar(),
        '/video_call': (context) => const VideoCallScreen(),
      },
    );
  }
}
