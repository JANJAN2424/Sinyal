import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sinyal/services/firebase_service.dart';
import 'package:sinyal/widgets/app_background.dart';

const _loginTextPrimary = Color(0xFFF3F6FB);
const _loginTextSecondary = Color(0xFFB2C0D0);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isSigningIn = false;

  Future<void> _handleGoogleSignIn() async {
    if (_isSigningIn) {
      return;
    }

    setState(() {
      _isSigningIn = true;
    });

    try {
      final user = await FirebaseService().signInWithGoogle();
      if (!mounted) {
        return;
      }

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google sign-in was cancelled.'),
          ),
        );
        return;
      }

      Navigator.of(context).pushReplacementNamed('/home');
    } on FirebaseAuthException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message ?? 'Google sign-in failed. Please try again.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong during Google sign-in.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSigningIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.36,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isShortScreen = constraints.maxHeight < 760;
              final isNarrowScreen = constraints.maxWidth < 360;
              final horizontalPadding = isNarrowScreen ? 16.0 : 20.0;
              final topPadding = isShortScreen ? 26.0 : 40.0;
              final logoHeight = isShortScreen ? 96.0 : 120.0;
              final cardHorizontalPadding = isNarrowScreen ? 18.0 : 22.0;
              final cardVerticalPadding = isShortScreen ? 22.0 : 28.0;
              final titleSize = isNarrowScreen ? 26.0 : 30.0;
              final bodySize = isNarrowScreen ? 14.0 : 15.0;
              final sectionGap = isShortScreen ? 20.0 : 28.0;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      topPadding,
                      horizontalPadding,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Image.asset(
                            'assets/icons/logo.png',
                            height: logoHeight,
                            fit: BoxFit.contain,
                          ),
                        ),
                        SizedBox(height: sectionGap),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: cardHorizontalPadding,
                            vertical: cardVerticalPadding,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.22),
                                blurRadius: 26,
                                offset: const Offset(0, 18),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Welcome to SINYAL',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _loginTextPrimary,
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Stay connected to emergency alerts, incidents, and response updates in one place.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _loginTextSecondary,
                                  fontSize: bodySize,
                                  height: 1.5,
                                ),
                              ),
                              SizedBox(height: isShortScreen ? 22 : 26),
                              const _InfoRow(
                                icon: Icons.notifications_active_rounded,
                                label: 'Receive alert updates quickly',
                              ),
                              const SizedBox(height: 12),
                              const _InfoRow(
                                icon: Icons.map_rounded,
                                label: 'Track incidents and response areas',
                              ),
                              const SizedBox(height: 12),
                              const _InfoRow(
                                icon: Icons.report_problem_rounded,
                                label: 'Report emergencies with one tap',
                              ),
                              SizedBox(height: isShortScreen ? 22 : 28),
                              _GoogleButton(
                                isLoading: _isSigningIn,
                                onPressed: _handleGoogleSignIn,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isShortScreen ? 18 : 24),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'By continuing, you agree to use SINYAL for emergency response coordination.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _loginTextSecondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({
    required this.onPressed,
    required this.isLoading,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactButton = constraints.maxWidth < 310;
        final iconSize = compactButton ? 20.0 : 24.0;
        final fontSize = compactButton ? 14.0 : 16.0;
        final gap = compactButton ? 8.0 : 12.0;

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF18202C),
              disabledBackgroundColor: Colors.white.withValues(alpha: 0.92),
              disabledForegroundColor: const Color(0xFF18202C),
              elevation: 0,
              minimumSize: Size.fromHeight(compactButton ? 54 : 58),
              padding: EdgeInsets.symmetric(
                vertical: compactButton ? 14 : 16,
                horizontal: compactButton ? 14 : 18,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: _LoginColors.panelBorder),
              ),
            ),
            child: isLoading
                ? SizedBox(
                    width: compactButton ? 22 : 24,
                    height: compactButton ? 22 : 24,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF4285F4),
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/icons/google.png',
                        width: iconSize,
                        height: iconSize,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: gap),
                      Flexible(
                        child: Text(
                          'Continue with Google',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFE53935).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFFFF7062), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: _loginTextPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginColors {
  static const panelBorder = Color(0xFFD3D8DF);
}
