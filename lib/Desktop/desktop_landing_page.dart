import 'package:flutter/material.dart';

import 'desktop_admin_constants.dart';

class AdminDesktopLandingPage extends StatelessWidget {
  const AdminDesktopLandingPage({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final titleSize = compact ? 34.0 : 46.0;
    final logoHeight = compact ? 90.0 : 112.0;

    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 24 : 32,
        compact ? 24 : 30,
        compact ? 24 : 32,
        compact ? 24 : 30,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(34),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: desktopDangerTop.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: desktopDangerTop.withValues(alpha: 0.28),
              ),
            ),
            child: const Text(
              'Desktop Admin Access',
              style: TextStyle(
                color: Color(0xFFFFC7C2),
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.35,
              ),
            ),
          ),
          SizedBox(height: compact ? 20 : 28),
          Image.asset(
            'assets/icons/logo.png',
            height: logoHeight,
            fit: BoxFit.contain,
          ),
          SizedBox(height: compact ? 20 : 24),
          Text(
            'SINYAL Admin Command Center',
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: titleSize,
              fontWeight: FontWeight.w900,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Review incoming emergency reports, monitor live activity, and coordinate response updates from one secure desktop workspace.',
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 16,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: compact ? 24 : 30),
          const _AdminDesktopFeatureRow(
            icon: Icons.emergency_share_rounded,
            title: 'Incoming Reports',
            description: 'Track emergency and incident submissions in one queue.',
          ),
          const SizedBox(height: 14),
          const _AdminDesktopFeatureRow(
            icon: Icons.satellite_alt_rounded,
            title: 'Live Monitoring',
            description: 'Follow map activity, locations, and alerts in real time.',
          ),
          const SizedBox(height: 14),
          const _AdminDesktopFeatureRow(
            icon: Icons.groups_rounded,
            title: 'Team Coordination',
            description: 'Support responders and keep operations aligned.',
          ),
        ],
      ),
    );
  }
}

class _AdminDesktopFeatureRow extends StatelessWidget {
  const _AdminDesktopFeatureRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: desktopDangerTop.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: const Color(0xFFFF7062),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: desktopTextPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: desktopTextSecondary,
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}