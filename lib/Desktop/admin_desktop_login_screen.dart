import 'package:flutter/material.dart';
import 'package:sinyal/AndroidScreen/login_screen.dart';
import 'package:sinyal/services/admin_session_service.dart';
import 'package:sinyal/widgets/app_background.dart';

import 'desktop_admin_constants.dart';
import 'desktop_landing_page.dart';

class ResponsiveLoginScreen extends StatelessWidget {
  const ResponsiveLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktopBreakpoint) {
      return const AdminDesktopLoginScreen();
    }
    return const LoginScreen();
  }
}

class AdminDesktopLoginScreen extends StatefulWidget {
  const AdminDesktopLoginScreen({super.key});

  @override
  State<AdminDesktopLoginScreen> createState() =>
      _AdminDesktopLoginScreenState();
}

class _AdminDesktopLoginScreenState extends State<AdminDesktopLoginScreen> {
  bool _isSigningIn = false;
  bool _obscurePassword = true;
  String? _errorText;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _redirectIfAdminSessionExists();
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleDesktopSignIn() async {
    if (_isSigningIn) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSigningIn = true;
      _errorText = null;
    });

    try {
      final username = _usernameController.text.trim();
      final password = _passwordController.text;

      if (username != desktopAdminUsername ||
          password != desktopAdminPassword) {
        setState(() {
          _errorText = 'Invalid admin username or password.';
        });
        return;
      }

      await AdminSessionService.instance.setAdminLoggedIn(true);

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacementNamed('/admin-home');
    } finally {
      if (mounted) {
        setState(() {
          _isSigningIn = false;
        });
      }
    }
  }

  Future<void> _redirectIfAdminSessionExists() async {
    final isAdminLoggedIn = await AdminSessionService.instance
        .isAdminLoggedIn();
    if (!mounted || !isAdminLoggedIn) {
      return;
    }

    Navigator.of(context).pushReplacementNamed('/admin-home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.38,
        topColor: const Color(0xFF16202D),
        bottomColor: const Color(0xFF101722),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompactDesktop = constraints.maxWidth < 1120;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
                    child: isCompactDesktop
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const AdminDesktopLandingPage(compact: true),
                              const SizedBox(height: 22),
                              _AdminDesktopLoginCard(
                                isSigningIn: _isSigningIn,
                                usernameController: _usernameController,
                                passwordController: _passwordController,
                                obscurePassword: _obscurePassword,
                                errorText: _errorText,
                                onPressed: _handleDesktopSignIn,
                                onTogglePasswordVisibility: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(
                                flex: 12,
                                child: AdminDesktopLandingPage(),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 7,
                                child: _AdminDesktopLoginCard(
                                  isSigningIn: _isSigningIn,
                                  usernameController: _usernameController,
                                  passwordController: _passwordController,
                                  obscurePassword: _obscurePassword,
                                  errorText: _errorText,
                                  onPressed: _handleDesktopSignIn,
                                  onTogglePasswordVisibility: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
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

class _AdminDesktopLoginCard extends StatelessWidget {
  const _AdminDesktopLoginCard({
    required this.isSigningIn,
    required this.usernameController,
    required this.passwordController,
    required this.obscurePassword,
    required this.errorText,
    required this.onPressed,
    required this.onTogglePasswordVisibility,
  });

  final bool isSigningIn;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final String? errorText;
  final VoidCallback onPressed;
  final VoidCallback onTogglePasswordVisibility;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 26,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Admin Sign In',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Use the desktop admin credentials to open the SINYAL command center.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Desktop Credentials',
                  style: TextStyle(
                    color: desktopTextPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Username: Master123\nPassword: Master123@',
                  style: TextStyle(
                    color: desktopTextSecondary,
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _AdminDesktopInputField(
            controller: usernameController,
            label: 'Username',
            hintText: 'Enter admin username',
            icon: Icons.person_rounded,
            enabled: !isSigningIn,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          _AdminDesktopInputField(
            controller: passwordController,
            label: 'Password',
            hintText: 'Enter admin password',
            icon: Icons.lock_rounded,
            enabled: !isSigningIn,
            obscureText: obscurePassword,
            onSubmitted: (_) => onPressed(),
            suffixIcon: IconButton(
              onPressed: isSigningIn ? null : onTogglePasswordVisibility,
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                color: desktopTextSecondary,
              ),
            ),
          ),
          if (errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              errorText!,
              style: const TextStyle(
                color: Color(0xFFFF9084),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSigningIn ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF18202C),
                disabledBackgroundColor: Colors.white.withValues(alpha: 0.92),
                disabledForegroundColor: const Color(0xFF18202C),
                elevation: 0,
                minimumSize: const Size.fromHeight(58),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Color(0xFFD3D8DF)),
                ),
              ),
              child: isSigningIn
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF18202C),
                        ),
                      ),
                    )
                  : const Text(
                      'Sign In to Admin',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Desktop access is limited to authorized administrators.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminDesktopInputField extends StatelessWidget {
  const _AdminDesktopInputField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.icon,
    this.enabled = true,
    this.obscureText = false,
    this.textInputAction,
    this.onSubmitted,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData icon;
  final bool enabled;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final enabledBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
    );

    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: const TextStyle(
        color: desktopTextPrimary,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        labelStyle: const TextStyle(color: desktopTextSecondary),
        hintStyle: TextStyle(
          color: desktopTextSecondary.withValues(alpha: 0.72),
        ),
        prefixIcon: Icon(icon, color: desktopTextSecondary),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        enabledBorder: enabledBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFFF7062), width: 1.2),
        ),
        disabledBorder: enabledBorder,
        border: enabledBorder,
      ),
    );
  }
}
