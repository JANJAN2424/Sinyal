import 'package:sinyal/AndroidScreen/emergency_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:sinyal/Desktop/admin_map_checker_screen.dart';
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
      onGenerateRoute: _buildRoute,
    );
  }
}

Route<dynamic>? _buildRoute(RouteSettings settings) {
  final builder = _routeBuilders[settings.name];
  if (builder == null) {
    return null;
  }

  if (_isAdminWorkspaceRoute(settings.name)) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final easedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(
          opacity: easedAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.025, 0),
              end: Offset.zero,
            ).animate(easedAnimation),
            child: child,
          ),
        );
      },
    );
  }

  return MaterialPageRoute<void>(
    settings: settings,
    builder: builder,
  );
}

bool _isAdminWorkspaceRoute(String? routeName) {
  return routeName == '/admin-home' ||
      routeName == '/admin-updates' ||
      routeName == '/admin-map-checker';
}

final Map<String, WidgetBuilder> _routeBuilders = {
  '/home': (context) => const ResponsiveHomeScreen(),
  '/emergency-report': (context) => const EmergencyReportScreen(),
  '/incident-report': (context) => const IncidentReportScreen(),
  '/login': (context) => const ResponsiveLoginScreen(),
  '/admin-home': (context) => const AdminDesktopHomeScreen(),
  '/admin-login': (context) => const AdminDesktopLoginScreen(),
  '/admin-updates': (context) => const AdminRecentUpdatesScreen(),
  '/admin-map-checker': (context) => const AdminMapCheckerScreen(),
  '/profile': (context) => const ProfileScreen(),
  '/splash': (context) => const SinYalSplashScreen(),
};
