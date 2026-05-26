import 'package:flutter/material.dart';
import 'package:sinyal/Desktop/admin_accounts.dart';
import 'package:sinyal/services/admin_session_service.dart';
import 'package:sinyal/services/firebase_service.dart';
import 'package:sinyal/widgets/app_background.dart';

class SinYalSplashScreen extends StatefulWidget {
  const SinYalSplashScreen({super.key});

  @override
  State<SinYalSplashScreen> createState() => _SinYalSplashScreenState();
}

class _SinYalSplashScreenState extends State<SinYalSplashScreen>
    with SingleTickerProviderStateMixin {
  static const _navigationDelay = Duration(milliseconds: 2800);

  late final AnimationController _controller;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _detailsOpacity;
  late final Animation<double> _progressValue;
  late final Animation<Offset> _contentSlide;
  late final Animation<Offset> _statusSlide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.38, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.46, curve: Curves.easeOutBack),
      ),
    );
    _detailsOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.25, 0.9, curve: Curves.easeOut),
    );
    _progressValue = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 1.0, curve: Curves.easeInOutCubic),
    );
    _contentSlide =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.1, 0.7, curve: Curves.easeOutCubic),
          ),
        );
    _statusSlide = Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _controller.forward();

    _startNavigation();
  }

  Future<void> _startNavigation() async {
    final nextRouteFuture = _resolveNextRoute();
    await Future.delayed(_navigationDelay);

    if (!mounted) {
      return;
    }

    final nextRoute = await nextRouteFuture;
    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacementNamed(nextRoute);
  }

  Future<String> _resolveNextRoute() async {
    final firebaseService = FirebaseService();
    final isAdminLoggedIn = await AdminSessionService.instance
        .isAdminLoggedIn();
    final restoredUser = await firebaseService.restoreCurrentUser();
    final isAuthorizedAdmin = isAuthorizedDesktopAdminEmail(
      restoredUser?.email,
    );

    if (isAdminLoggedIn && isAuthorizedAdmin) {
      return '/home';
    }
    if (isAdminLoggedIn && !isAuthorizedAdmin) {
      await AdminSessionService.instance.clearAdminSession();
    }

    if (isAuthorizedAdmin) {
      await AdminSessionService.instance.setAdminLoggedIn(true);
      return '/home';
    }

    final hasAuthenticatedSession =
        restoredUser != null && !restoredUser.isAnonymous;
    return hasAuthenticatedSession ? '/home' : '/login';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.34,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Column(
              children: [
                const Spacer(flex: 2),
                SlideTransition(
                  position: _contentSlide,
                  child: FadeTransition(
                    opacity: _logoOpacity,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 26,
                              vertical: 22,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.24),
                                  blurRadius: 28,
                                  offset: const Offset(0, 18),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/icons/logo.png',
                              height: 104,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 26),
                          FadeTransition(
                            opacity: _detailsOpacity,
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFE53935,
                                    ).withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(
                                      color: const Color(
                                        0xFFE53935,
                                      ).withValues(alpha: 0.28),
                                    ),
                                  ),
                                  child: const Text(
                                    'Emergency Response Network',
                                    style: TextStyle(
                                      color: Color(0xFFFFC7C2),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.35,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Report fast. Respond faster.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFFD4DCE8),
                                    fontSize: 17,
                                    height: 1.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                SlideTransition(
                  position: _statusSlide,
                  child: FadeTransition(
                    opacity: _detailsOpacity,
                    child: AnimatedBuilder(
                      animation: _progressValue,
                      builder: (context, child) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: const [
                                  Icon(
                                    Icons.emergency_share_rounded,
                                    color: Color(0xFFFF6B5D),
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Launching your emergency dashboard',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Syncing alerts, map layers, and response channels.',
                                style: TextStyle(
                                  color: Color(0xFFADBBCB),
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: _progressValue.value,
                                  minHeight: 8,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFFE53935),
                                      ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
