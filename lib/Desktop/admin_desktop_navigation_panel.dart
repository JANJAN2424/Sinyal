import 'package:flutter/material.dart';

import 'desktop_admin_constants.dart';

enum AdminDesktopSection { dashboard, updates, mapChecker }

class AdminDesktopPageShell extends StatelessWidget {
  const AdminDesktopPageShell({
    super.key,
    required this.currentSection,
    required this.child,
    this.compactBreakpoint = 1180,
  });

  final AdminDesktopSection currentSection;
  final Widget child;
  final double compactBreakpoint;

  static const _pagePadding = EdgeInsets.fromLTRB(24, 24, 24, 30);
  static const _sidebarWidth = 292.0;
  static const _sidebarGap = 24.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < compactBreakpoint;

        if (isCompact) {
          return SingleChildScrollView(
            padding: _pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdminDesktopNavigationPanel(currentSection: currentSection),
                const SizedBox(height: 22),
                child,
              ],
            ),
          );
        }

        return Padding(
          padding: _pagePadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _sidebarWidth,
                child: AdminDesktopNavigationPanel(
                  currentSection: currentSection,
                ),
              ),
              const SizedBox(width: _sidebarGap),
              Expanded(
                child: SingleChildScrollView(child: child),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AdminDesktopNavigationPanel extends StatelessWidget {
  const AdminDesktopNavigationPanel({
    super.key,
    required this.currentSection,
  });

  final AdminDesktopSection currentSection;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: desktopAccentRose.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: desktopAccentRose.withValues(alpha: 0.24),
              ),
            ),
            child: const Text(
              'Desktop Admin Access',
              style: TextStyle(
                color: Color(0xFFFFD0CB),
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.35,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Image.asset(
                  'assets/icons/logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SINYAL',
                      style: TextStyle(
                        color: desktopTextPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Admin Navigation',
                      style: TextStyle(
                        color: desktopTextSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Use these shortcuts to move between the dashboard, mobile updates, and coordinate checker.',
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 13,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          _AdminDesktopNavButton(
            title: 'Dashboard',
            description: 'Monitor live reports and synced field activity.',
            icon: Icons.space_dashboard_rounded,
            isActive: currentSection == AdminDesktopSection.dashboard,
            accent: desktopAccentBlue,
            onTap: currentSection == AdminDesktopSection.dashboard
                ? null
                : () {
                    _openAdminSection(context, '/admin-home');
                  },
          ),
          const SizedBox(height: 14),
          _AdminDesktopNavButton(
            title: 'Recent Updates',
            description: 'Publish and edit the updates shown on mobile.',
            icon: Icons.campaign_rounded,
            isActive: currentSection == AdminDesktopSection.updates,
            accent: desktopAccentMint,
            onTap: currentSection == AdminDesktopSection.updates
                ? null
                : () {
                    _openAdminSection(context, '/admin-updates');
                  },
          ),
          const SizedBox(height: 14),
          _AdminDesktopNavButton(
            title: 'Map Checker',
            description: 'Paste coordinates and verify exact locations.',
            icon: Icons.map_rounded,
            isActive: currentSection == AdminDesktopSection.mapChecker,
            accent: desktopAccentAmber,
            onTap: currentSection == AdminDesktopSection.mapChecker
                ? null
                : () {
                    _openAdminSection(context, '/admin-map-checker');
                  },
          ),
        ],
      ),
    );
  }

  void _openAdminSection(BuildContext context, String routeName) {
    Navigator.of(context).pushNamedAndRemoveUntil(routeName, (route) => false);
  }
}

class _AdminDesktopNavButton extends StatelessWidget {
  const _AdminDesktopNavButton({
    required this.title,
    required this.description,
    required this.icon,
    required this.isActive,
    required this.accent,
    this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool isActive;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = isActive
        ? accent.withValues(alpha: 0.18)
        : Colors.white.withValues(alpha: 0.04);
    final borderColor = isActive
        ? accent.withValues(alpha: 0.28)
        : Colors.white.withValues(alpha: 0.08);
    final iconBackground = isActive
        ? accent.withValues(alpha: 0.22)
        : Colors.white.withValues(alpha: 0.06);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        decoration: BoxDecoration(
          color: activeColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: desktopTextPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(
                      color: desktopTextSecondary,
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              isActive ? Icons.check_circle_rounded : Icons.arrow_forward_rounded,
              color: accent,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
