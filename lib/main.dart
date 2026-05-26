import 'package:sinyal/AndroidScreen/emergency_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:sinyal/Desktop/admin_recent_updates_screen.dart';
import 'package:sinyal/Desktop/d_landing_page.dart';
import 'package:sinyal/AndroidScreen/incident_report_screen.dart';
import 'package:sinyal/AndroidScreen/profile_screen.dart';
import 'package:sinyal/AndroidScreen/splash_screen.dart';
import 'package:sinyal/services/firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SINYAL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF101722),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF1C2633),
          contentTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      home: const SinYalSplashScreen(),
      routes: {
        '/home': (context) => const ResponsiveHomeScreen(),
        '/emergency-report': (context) => const EmergencyReportScreen(),
        '/incident-report': (context) => const IncidentReportScreen(),
        '/login': (context) => const ResponsiveLoginScreen(),
        '/admin-home': (context) => const AdminDesktopHomeScreen(),
        '/admin-login': (context) => const AdminDesktopLoginScreen(),
        '/admin-updates': (context) => const AdminRecentUpdatesScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/splash': (context) => const SinYalSplashScreen(),
      },
    );
  }
}
