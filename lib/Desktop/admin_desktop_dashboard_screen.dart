import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sinyal/AndroidScreen/home.dart';
import 'package:sinyal/Desktop/admin_desktop_navigation_panel.dart';
import 'package:sinyal/services/admin_session_service.dart';
import 'package:sinyal/services/firebase_service.dart';
import 'package:sinyal/widgets/app_background.dart';

import 'admin_accounts.dart';
import 'desktop_admin_constants.dart';

class ResponsiveHomeScreen extends StatefulWidget {
  const ResponsiveHomeScreen({super.key});

  @override
  State<ResponsiveHomeScreen> createState() => _ResponsiveHomeScreenState();
}

class _ResponsiveHomeScreenState extends State<ResponsiveHomeScreen> {
  late final Future<User?> _restoredUserFuture;

  @override
  void initState() {
    super.initState();
    _restoredUserFuture = FirebaseService().restoreCurrentUser();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _restoredUserFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: AppBackground(
              imageOpacity: 0.28,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    desktopAccentBlue,
                  ),
                ),
              ),
            ),
          );
        }

        final width = MediaQuery.sizeOf(context).width;
        final restoredUser = snapshot.data ?? FirebaseService().currentUser;
        final isAuthorizedAdmin = isAuthorizedDesktopAdminEmail(
          restoredUser?.email,
        );
        if (width >= desktopBreakpoint && isAuthorizedAdmin) {
          return const AdminDesktopHomeScreen();
        }
        return const HomeScreen();
      },
    );
  }
}

class AdminDesktopHomeScreen extends StatefulWidget {
  const AdminDesktopHomeScreen({super.key});

  @override
  State<AdminDesktopHomeScreen> createState() => _AdminDesktopHomeScreenState();
}

class _AdminDesktopHomeScreenState extends State<AdminDesktopHomeScreen> {
  bool _isLoggingOut = false;
  bool _isPreparingFeed = true;
  String? _feedStatusMessage;

  @override
  void initState() {
    super.initState();
    _prepareFeed();
  }

  Future<void> _prepareFeed() async {
    try {
      final restoredUser = await FirebaseService().restoreCurrentUser();
      if (!isAuthorizedDesktopAdminEmail(
        restoredUser?.email,
      )) {
        throw FirebaseAuthException(
          code: 'admin-auth-required',
          message:
              'Sign in with an authorized admin email before opening the desktop report feed.',
        );
      }
      await FirebaseService().ensureFieldReportAccess();
      if (mounted) {
        setState(() {
          _feedStatusMessage = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _feedStatusMessage = FirebaseService().describeFieldReportError(
            error,
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPreparingFeed = false;
        });
      }
    }
  }

  Future<void> _handleRefreshFeed() async {
    if (_isPreparingFeed || _isLoggingOut) {
      return;
    }

    if (mounted) {
      setState(() {
        _isPreparingFeed = true;
      });
    }

    try {
      final restoredUser = await FirebaseService().restoreCurrentUser();
      if (!isAuthorizedDesktopAdminEmail(
        restoredUser?.email,
      )) {
        throw FirebaseAuthException(
          code: 'admin-auth-required',
          message:
              'Sign in with an authorized admin email before opening the desktop report feed.',
        );
      }
      await FirebaseService().ensureFieldReportAccess();
      if (mounted) {
        setState(() {
          _feedStatusMessage = null;
        });
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Admin desktop feed refreshed.')),
        );
    } catch (error) {
      if (mounted) {
        setState(() {
          _feedStatusMessage = FirebaseService().describeFieldReportError(
            error,
          );
        });
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(FirebaseService().describeFieldReportError(error)),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isPreparingFeed = false;
        });
      }
    }
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) {
      return;
    }

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await AdminSessionService.instance.clearAdminSession();

      if (FirebaseService().hasAuthenticatedSession) {
        await FirebaseService().signOut();
      }

      if (!mounted) {
        return;
      }

      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/admin-login', (route) => false);
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logout failed. Please try again.')),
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
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : user?.email ?? 'Admin User';
    final now = DateTime.now();

    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.32,
        topColor: const Color(0xFF152131),
        bottomColor: desktopCanvas,
        child: SafeArea(
          child: AdminDesktopPageShell(
            currentSection: AdminDesktopSection.dashboard,
            child: _DashboardMainContent(
              name: name,
              now: now,
              isPreparingFeed: _isPreparingFeed,
              feedStatusMessage: _feedStatusMessage,
              isLoggingOut: _isLoggingOut,
              onRefresh: _handleRefreshFeed,
              onLogout: _isLoggingOut ? null : _handleLogout,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardMainContent extends StatefulWidget {
  const _DashboardMainContent({
    required this.name,
    required this.now,
    required this.isPreparingFeed,
    required this.feedStatusMessage,
    required this.isLoggingOut,
    required this.onRefresh,
    required this.onLogout,
  });

  final String name;
  final DateTime now;
  final bool isPreparingFeed;
  final String? feedStatusMessage;
  final bool isLoggingOut;
  final VoidCallback? onRefresh;
  final VoidCallback? onLogout;

  @override
  State<_DashboardMainContent> createState() => _DashboardMainContentState();
}

class _DashboardMainContentState extends State<_DashboardMainContent> {
  late final AudioPlayer _reportAlertPlayer;
  var _knownReportIds = <String>{};
  var _hasSeededReportIds = false;

  @override
  void initState() {
    super.initState();
    _reportAlertPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  }

  @override
  void dispose() {
    _reportAlertPlayer.dispose();
    super.dispose();
  }

  void _syncReportAlert(List<Map<String, dynamic>> reports) {
    final currentReportIds = reports
        .map((report) => report['id'])
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet();

    if (!_hasSeededReportIds) {
      _knownReportIds = currentReportIds;
      _hasSeededReportIds = true;
      return;
    }

    final hasNewReport = currentReportIds.any(
      (id) => !_knownReportIds.contains(id),
    );
    _knownReportIds = currentReportIds;

    if (!hasNewReport) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _playReportAlert();
      }
    });
  }

  Future<void> _playReportAlert() async {
    try {
      await _reportAlertPlayer.stop();
      await _reportAlertPlayer.play(
        AssetSource('sounds/emergency_alert.wav'),
      );
    } catch (error) {
      debugPrint('Unable to play report alert sound: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DashboardHeader(
          name: widget.name,
          now: widget.now,
          isPreparingFeed: widget.isPreparingFeed,
          isLoggingOut: widget.isLoggingOut,
          onRefresh: widget.onRefresh,
          onLogout: widget.onLogout,
        ),
        const SizedBox(height: 20),
        if (widget.isPreparingFeed)
          const _DashboardLoadingState()
        else
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirebaseService().getRecentFieldReports(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _DashboardErrorState(
                  message: FirebaseService().describeFieldReportError(
                    snapshot.error!,
                  ),
                );
              }

              final reports = snapshot.data ?? const <Map<String, dynamic>>[];
              if (snapshot.hasData) {
                _syncReportAlert(reports);
              }

              if (widget.feedStatusMessage != null && reports.isEmpty) {
                return _DashboardErrorState(
                  message: widget.feedStatusMessage!,
                );
              }
              final summary = _ReportSummary.fromReports(reports);

              return _LiveReportsContent(reports: reports, summary: summary);
            },
          ),
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.name,
    required this.now,
    required this.isPreparingFeed,
    required this.isLoggingOut,
    required this.onRefresh,
    required this.onLogout,
  });

  final String name;
  final DateTime now;
  final bool isPreparingFeed;
  final bool isLoggingOut;
  final VoidCallback? onRefresh;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 18,
      runSpacing: 18,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Connected Operations Overview',
                style: TextStyle(
                  color: desktopAccentBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.35,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Welcome back, $name',
                style: const TextStyle(
                  color: desktopTextPrimary,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${_formatCommandDate(now)}  •  ${_formatClock(now)} SGT  •  Android reports sync to this dashboard automatically.',
                style: const TextStyle(
                  color: desktopTextSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _HeaderRefreshButton(
              isRefreshing: isPreparingFeed,
              onPressed: onRefresh,
            ),
            const SizedBox(height: 12),
            _HeaderAccountPanel(
              name: name,
              isLoggingOut: isLoggingOut,
              onLogout: onLogout,
            ),
          ],
        ),
      ],
    );
  }
}

class _LiveReportsContent extends StatelessWidget {
  const _LiveReportsContent({required this.reports, required this.summary});

  final List<Map<String, dynamic>> reports;
  final _ReportSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryGrid(summary: summary),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final isStacked = constraints.maxWidth < 1080;

            if (isStacked) {
              return Column(
                children: [
                  _RecentReportsCard(reports: reports),
                  const SizedBox(height: 18),
                  _FeedDetailsCard(summary: summary, reports: reports),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 9, child: _RecentReportsCard(reports: reports)),
                const SizedBox(width: 18),
                Expanded(
                  flex: 4,
                  child: _FeedDetailsCard(summary: summary, reports: reports),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final _ReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final items = [
      _SummaryCardData(
        icon: Icons.inventory_2_rounded,
        label: 'Recent reports',
        value: summary.totalReports.toString(),
        caption: 'Live reports now shared between Android and desktop.',
        accent: desktopAccentBlue,
      ),
      _SummaryCardData(
        icon: Icons.warning_amber_rounded,
        label: 'Emergency',
        value: summary.emergencyReports.toString(),
        caption: 'Reports created from the Android emergency screen.',
        accent: desktopAccentRose,
      ),
      _SummaryCardData(
        icon: Icons.report_problem_rounded,
        label: 'Incident',
        value: summary.incidentReports.toString(),
        caption: 'Reports created from the Android incident screen.',
        accent: desktopAccentAmber,
      ),
      _SummaryCardData(
        icon: Icons.location_on_rounded,
        label: 'With GPS',
        value: summary.locationReadyReports.toString(),
        caption: 'Reports that included a usable device location.',
        accent: desktopAccentMint,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final columns = constraints.maxWidth >= 1250
            ? 4
            : constraints.maxWidth >= 760
            ? 2
            : 1;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map(
                (item) => SizedBox(
                  width: itemWidth,
                  child: _SummaryCard(item: item),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _RecentReportsCard extends StatefulWidget {
  const _RecentReportsCard({required this.reports});

  final List<Map<String, dynamic>> reports;

  @override
  State<_RecentReportsCard> createState() => _RecentReportsCardState();
}

class _RecentReportsCardState extends State<_RecentReportsCard> {
  final ScrollController _reportsScrollController = ScrollController();
  String? _deletingReportId;

  @override
  void dispose() {
    _reportsScrollController.dispose();
    super.dispose();
  }

  Future<void> _handleDeleteReport(Map<String, dynamic> report) async {
    final reportId = report['id'] as String?;
    if (reportId == null || reportId.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('This report cannot be deleted yet.')),
        );
      return;
    }

    final title = report['title'] as String? ?? 'this report';
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Delete Report',
            style: TextStyle(color: desktopTextPrimary),
          ),
          content: Text(
            'Remove "$title" from the Android reports feed?',
            style: const TextStyle(color: desktopTextSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD94A3C),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    setState(() {
      _deletingReportId = reportId;
    });

    try {
      await FirebaseService().deleteFieldReport(reportId);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Report deleted.')));
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(FirebaseService().describeFieldReportError(error)),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _deletingReportId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxReportListHeight =
        (MediaQuery.sizeOf(context).height * 0.56).clamp(280.0, 620.0).toDouble();

    return _DashboardPanel(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Android Reports',
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Every emergency and incident submitted from the Android app flows into this live desk view.',
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 14,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          if (widget.reports.isEmpty)
            const _EmptyReportsState()
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxReportListHeight),
              child: Scrollbar(
                controller: _reportsScrollController,
                thumbVisibility: widget.reports.length > 3,
                trackVisibility: widget.reports.length > 3,
                radius: const Radius.circular(999),
                child: ListView.separated(
                  controller: _reportsScrollController,
                  primary: false,
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.only(right: 10),
                  itemCount: widget.reports.length,
                  itemBuilder: (context, index) {
                    final report = widget.reports[index];
                    final reportId = report['id'] as String?;

                    return _ReportTile(
                      report: report,
                      isDeleting:
                          reportId != null && reportId == _deletingReportId,
                      onDelete: () => _handleDeleteReport(report),
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FeedDetailsCard extends StatelessWidget {
  const _FeedDetailsCard({required this.summary, required this.reports});

  final _ReportSummary summary;
  final List<Map<String, dynamic>> reports;

  @override
  Widget build(BuildContext context) {
    final latestReport = reports.isNotEmpty ? reports.first : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DashboardPanel(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Feed Health',
                style: TextStyle(
                  color: desktopTextPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              _HealthLine(
                label: 'Latest report',
                value: summary.latestReportLabel,
              ),
              const SizedBox(height: 10),
              _HealthLine(
                label: 'Last activity',
                value: summary.latestActivityLabel,
              ),
              const SizedBox(height: 10),
              _HealthLine(
                label: 'GPS attached',
                value: '${summary.locationReadyReports} reports',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _DashboardPanel(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Top Report Types',
                style: TextStyle(
                  color: desktopTextPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              if (summary.typeCounts.isEmpty)
                const Text(
                  'No report types yet.',
                  style: TextStyle(
                    color: desktopTextSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                for (final entry in summary.typeCounts.entries) ...[
                  _TypeCountRow(
                    label: _capitalizeWords(entry.key),
                    value: entry.value,
                  ),
                  const SizedBox(height: 10),
                ],
              if (latestReport != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Latest location',
                        style: TextStyle(
                          color: desktopTextSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _reportLocationLabel(latestReport),
                        style: const TextStyle(
                          color: desktopTextPrimary,
                          fontSize: 13,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.item});

  final _SummaryCardData item;

  @override
  Widget build(BuildContext context) {
    return _DashboardPanel(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      backgroundColor: desktopSurface.withValues(alpha: 0.96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: item.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(item.icon, color: item.accent, size: 24),
          ),
          const SizedBox(height: 18),
          Text(
            item.label,
            style: const TextStyle(
              color: desktopTextSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.value,
            style: const TextStyle(
              color: desktopTextPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            item.caption,
            style: const TextStyle(
              color: desktopTextSecondary,
              fontSize: 12,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({
    required this.report,
    required this.onDelete,
    required this.isDeleting,
  });

  final Map<String, dynamic> report;
  final VoidCallback onDelete;
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final category = (report['category'] as String? ?? 'report').toLowerCase();
    final createdAt = _reportDateTime(report);
    final accent = category == 'emergency'
        ? desktopAccentRose
        : desktopAccentAmber;
    final description = (report['description'] as String? ?? '').trim();
    final coordinatesText = _reportCoordinatesText(report);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_reportIcon(report), color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report['title'] as String? ?? 'Unknown report',
                            style: const TextStyle(
                              color: desktopTextPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            category.toUpperCase(),
                            style: TextStyle(
                              color: accent,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          onPressed: isDeleting ? null : onDelete,
                          tooltip: 'Delete report',
                          constraints: const BoxConstraints.tightFor(
                            width: 34,
                            height: 34,
                          ),
                          padding: EdgeInsets.zero,
                          icon: isDeleting
                              ? const SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      desktopAccentRose,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.delete_outline_rounded,
                                  color: desktopAccentRose,
                                  size: 20,
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${report['reporterName'] as String? ?? 'Unknown user'}  •  ${_relativeTime(createdAt)}',
                      style: const TextStyle(
                        color: desktopTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                color: desktopTextSecondary,
                fontSize: 13,
                height: 1.55,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ReportMetaChip(
                icon: Icons.location_on_outlined,
                label: _reportLocationLabel(report),
                tooltip: coordinatesText == null
                    ? null
                    : 'Copy coordinates',
                onPressed: coordinatesText == null
                    ? null
                    : () => _copyCoordinates(context, coordinatesText),
              ),
              _ReportMetaChip(
                icon: Icons.schedule_rounded,
                label: _formatReportTimestamp(createdAt),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _copyCoordinates(
    BuildContext context,
    String coordinatesText,
  ) async {
    await Clipboard.setData(ClipboardData(text: coordinatesText));
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Copied coordinates: $coordinatesText')),
      );
  }
}

class _HeaderAccountPanel extends StatelessWidget {
  const _HeaderAccountPanel({
    required this.name,
    required this.isLoggingOut,
    required this.onLogout,
  });

  final String name;
  final bool isLoggingOut;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Signed in as',
                    style: TextStyle(
                      color: desktopTextSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    style: const TextStyle(
                      color: desktopTextPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            _HeaderAccountMenuButton(
              isLoggingOut: isLoggingOut,
              onLogout: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderRefreshButton extends StatelessWidget {
  const _HeaderRefreshButton({
    required this.isRefreshing,
    required this.onPressed,
  });

  final bool isRefreshing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: isRefreshing ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.08),
        foregroundColor: desktopTextPrimary,
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
        disabledForegroundColor: desktopTextPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
      ),
      icon: isRefreshing
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(desktopAccentBlue),
              ),
            )
          : const Icon(
              Icons.refresh_rounded,
              size: 18,
              color: desktopAccentBlue,
            ),
      label: Text(
        isRefreshing ? 'Refreshing...' : 'Refresh Feed',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _HeaderAccountMenuButton extends StatelessWidget {
  const _HeaderAccountMenuButton({
    required this.isLoggingOut,
    required this.onLogout,
  });

  final bool isLoggingOut;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_HeaderMenuAction>(
      enabled: !isLoggingOut,
      tooltip: 'Account menu',
      color: const Color(0xFF223143),
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      offset: const Offset(0, 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      onSelected: (_HeaderMenuAction action) {
        if (action == _HeaderMenuAction.logout) {
          onLogout?.call();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _HeaderMenuAction.logout,
          enabled: onLogout != null,
          child: const _HeaderMenuItemLabel(
            icon: Icons.logout_rounded,
            label: 'Log Out',
          ),
        ),
      ],
      child: Container(
        width: 58,
        height: 44,
        decoration: BoxDecoration(
          color: desktopAccentBlue.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: desktopAccentBlue.withValues(alpha: 0.18)),
        ),
        child: isLoggingOut
            ? const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.1,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      desktopAccentBlue,
                    ),
                  ),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.admin_panel_settings_rounded,
                    color: desktopAccentBlue,
                    size: 18,
                  ),
                  SizedBox(width: 2),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: desktopAccentBlue,
                    size: 20,
                  ),
                ],
              ),
      ),
    );
  }
}

class _HeaderMenuItemLabel extends StatelessWidget {
  const _HeaderMenuItemLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: desktopTextPrimary),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            color: desktopTextPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ReportMetaChip extends StatelessWidget {
  const _ReportMetaChip({
    required this.icon,
    required this.label,
    this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: desktopTextSecondary, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: desktopTextSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    if (onPressed == null) {
      return chip;
    }

    return Tooltip(
      message: tooltip ?? label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onPressed,
          child: chip,
        ),
      ),
    );
  }
}

class _HealthLine extends StatelessWidget {
  const _HealthLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: desktopTextSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: desktopTextPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _TypeCountRow extends StatelessWidget {
  const _TypeCountRow({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: desktopTextPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: desktopAccentBlue.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            value.toString(),
            style: const TextStyle(
              color: desktopAccentBlue,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardLoadingState extends StatelessWidget {
  const _DashboardLoadingState();

  @override
  Widget build(BuildContext context) {
    return _DashboardPanel(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 30),
      child: const Column(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation<Color>(desktopAccentBlue),
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Connecting the desktop feed to the shared Android report source...',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 14,
              height: 1.55,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardErrorState extends StatelessWidget {
  const _DashboardErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _DashboardPanel(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Desktop Feed Unavailable',
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              color: desktopTextSecondary,
              fontSize: 14,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyReportsState extends StatelessWidget {
  const _EmptyReportsState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_rounded, color: desktopTextSecondary, size: 34),
          SizedBox(height: 12),
          Text(
            'No live reports yet',
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Submit an emergency or incident from the Android app and it will appear here automatically.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 13,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardPanel extends StatelessWidget {
  const _DashboardPanel({
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white.withValues(alpha: 0.055),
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
      child: child,
    );
  }
}

class _SummaryCardData {
  const _SummaryCardData({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final Color accent;
}

class _ReportSummary {
  const _ReportSummary({
    required this.totalReports,
    required this.emergencyReports,
    required this.incidentReports,
    required this.locationReadyReports,
    required this.typeCounts,
    required this.latestReportLabel,
    required this.latestActivityLabel,
  });

  final int totalReports;
  final int emergencyReports;
  final int incidentReports;
  final int locationReadyReports;
  final Map<String, int> typeCounts;
  final String latestReportLabel;
  final String latestActivityLabel;

  factory _ReportSummary.fromReports(List<Map<String, dynamic>> reports) {
    var emergencyReports = 0;
    var incidentReports = 0;
    var locationReadyReports = 0;
    final typeCounts = <String, int>{};

    for (final report in reports) {
      final category = (report['category'] as String? ?? '').toLowerCase();
      final type = (report['type'] as String? ?? 'unknown').toLowerCase();

      if (category == 'emergency') {
        emergencyReports++;
      } else if (category == 'incident') {
        incidentReports++;
      }

      if (report['locationAvailable'] == true) {
        locationReadyReports++;
      }

      typeCounts[type] = (typeCounts[type] ?? 0) + 1;
    }

    final sortedEntries = typeCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final trimmedCounts = <String, int>{};
    for (final entry in sortedEntries.take(4)) {
      trimmedCounts[entry.key] = entry.value;
    }

    final latestReport = reports.isNotEmpty ? reports.first : null;
    final latestTitle = latestReport?['title'] as String?;
    final latestTime = latestReport == null
        ? null
        : _relativeTime(_reportDateTime(latestReport));

    return _ReportSummary(
      totalReports: reports.length,
      emergencyReports: emergencyReports,
      incidentReports: incidentReports,
      locationReadyReports: locationReadyReports,
      typeCounts: trimmedCounts,
      latestReportLabel: latestTitle ?? 'Waiting for first report',
      latestActivityLabel: latestTime ?? 'No activity yet',
    );
  }
}

enum _HeaderMenuAction { logout }

DateTime _reportDateTime(Map<String, dynamic> report) {
  final value = report['createdAtDate'];
  if (value is DateTime) {
    return value;
  }
  final fallbackIso = report['clientCreatedAt'] as String?;
  return DateTime.tryParse(fallbackIso ?? '') ?? DateTime.now();
}

String _reportLocationLabel(Map<String, dynamic> report) {
  final locationLabel = (report['locationLabel'] as String? ?? '').trim();
  if (locationLabel.isEmpty) {
    return 'Location unavailable';
  }
  return locationLabel;
}

String? _reportCoordinatesText(Map<String, dynamic> report) {
  final latitude = _doubleFromValue(report['latitude']);
  final longitude = _doubleFromValue(report['longitude']);
  if (latitude == null || longitude == null) {
    return null;
  }

  return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}

double? _doubleFromValue(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value);
  }
  return null;
}

IconData _reportIcon(Map<String, dynamic> report) {
  final type = (report['type'] as String? ?? '').toLowerCase();
  switch (type) {
    case 'fire':
      return Icons.local_fire_department_rounded;
    case 'flood':
      return Icons.flood_rounded;
    case 'earthquake':
      return Icons.public_rounded;
    case 'accident':
      return Icons.car_crash_rounded;
    default:
      return Icons.report_rounded;
  }
}

String _formatCommandDate(DateTime date) {
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}

String _formatClock(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}

String _formatReportTimestamp(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${date.month}/${date.day}  $hour:$minute $period';
}

String _relativeTime(DateTime date) {
  final difference = DateTime.now().difference(date);

  if (difference.inMinutes < 1) {
    return 'just now';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }
  if (difference.inHours < 24) {
    return '${difference.inHours} hr ago';
  }
  return '${difference.inDays} day ago';
}

String _capitalizeWords(String value) {
  return value
      .split(' ')
      .where((segment) => segment.isNotEmpty)
      .map(
        (segment) =>
            '${segment[0].toUpperCase()}${segment.substring(1).toLowerCase()}',
      )
      .join(' ');
}
