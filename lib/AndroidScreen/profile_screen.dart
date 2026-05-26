import 'package:flutter/material.dart';
import 'package:sinyal/services/firebase_service.dart';
import 'package:sinyal/widgets/app_background.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _offlineModeEnabled = true;
  bool _isLoggingOut = false;

  Future<void> _handleLogout() async {
    if (_isLoggingOut) {
      return;
    }

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await FirebaseService().signOut();
      if (!mounted) {
        return;
      }

      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logout failed. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseService().currentUser;
    final displayName = _displayName(user?.displayName, user?.email);
    final email = user?.email ?? 'No email available';

    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.34,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 380;
              final horizontalPadding = isCompact ? 12.0 : 14.0;
              final titleSize = isCompact ? 20.0 : 22.0;
              final emailSize = isCompact ? 13.0 : 14.0;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      20,
                      horizontalPadding,
                      24,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F4).withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.22),
                            blurRadius: 26,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 10, 14, 8),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: Color(0xFF3A4552),
                                  ),
                                ),
                                const _ProfileHeaderTitle(),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: const Color(0xFFD9DDE2).withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                                bottom: BorderSide(
                                  color: const Color(0xFFD9DDE2).withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Hero(
                                  tag: 'profile-avatar',
                                  child: _UserAvatar(
                                    photoUrl: user?.photoURL,
                                    name: displayName,
                                    radius: 26,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayName,
                                        style: TextStyle(
                                          color: const Color(0xFF202733),
                                          fontSize: titleSize,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        email,
                                        style: TextStyle(
                                          color: const Color(0xFF717C89),
                                          fontSize: emailSize,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _ProfileMenuRow(
                            icon: Icons.person_rounded,
                            label: 'Emergency Contacts',
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF7D8794),
                            ),
                          ),
                          _ProfileMenuRow(
                            icon: Icons.notifications_rounded,
                            label: 'Notification Settings',
                            trailing: Switch.adaptive(
                              value: _notificationsEnabled,
                              activeThumbColor: Colors.white,
                              activeTrackColor: const Color(0xFF1FB053),
                              inactiveThumbColor: Colors.white,
                              inactiveTrackColor: const Color(0xFFC2C8D0),
                              onChanged: (value) {
                                setState(() {
                                  _notificationsEnabled = value;
                                });
                              },
                            ),
                          ),
                          _ProfileMenuRow(
                            icon: Icons.dark_mode_rounded,
                            label: 'Offline Mode',
                            trailing: Switch.adaptive(
                              value: _offlineModeEnabled,
                              activeThumbColor: Colors.white,
                              activeTrackColor: const Color(0xFF1FB053),
                              inactiveThumbColor: Colors.white,
                              inactiveTrackColor: const Color(0xFFC2C8D0),
                              onChanged: (value) {
                                setState(() {
                                  _offlineModeEnabled = value;
                                });
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
                            child: SizedBox(
                              width: double.infinity,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFF4B3A),
                                      Color(0xFFE52F22),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                                child: ElevatedButton(
                                  onPressed:
                                      _isLoggingOut ? null : _handleLogout,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    disabledBackgroundColor: Colors.transparent,
                                    disabledForegroundColor: Colors.white,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: _isLoggingOut
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : const Text(
                                          'LOG OUT',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  String _displayName(String? name, String? email) {
    if (name != null && name.trim().isNotEmpty) {
      return name.trim();
    }
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'SINYAL User';
  }
}

class _ProfileHeaderTitle extends StatelessWidget {
  const _ProfileHeaderTitle();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: Color(0xFFD5D8DE),
          child: Icon(
            Icons.account_circle_rounded,
            color: Color(0xFF798290),
            size: 22,
          ),
        ),
        SizedBox(width: 10),
        Text(
          'My Profile',
          style: TextStyle(
            color: Color(0xFF303845),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.label,
    required this.trailing,
  });

  final IconData icon;
  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFD9DDE2).withValues(alpha: 0.85),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4A5562), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF313946),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({
    required this.photoUrl,
    required this.name,
    this.radius = 18,
  });

  final String? photoUrl;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;
    final fallbackLetter = name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : 'U';

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE0E4EA),
      foregroundImage: hasPhoto ? NetworkImage(photoUrl!) : null,
      child: hasPhoto
          ? null
          : Text(
              fallbackLetter,
              style: TextStyle(
                color: const Color(0xFF475261),
                fontSize: radius * 0.72,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}
