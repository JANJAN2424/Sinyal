import 'package:flutter/material.dart';
import 'package:sinyal/Desktop/admin_accounts.dart';
import 'package:sinyal/Desktop/desktop_admin_constants.dart';
import 'package:sinyal/Desktop/admin_desktop_navigation_panel.dart';
import 'package:sinyal/models/recent_update.dart';
import 'package:sinyal/services/admin_session_service.dart';
import 'package:sinyal/services/firebase_service.dart';
import 'package:sinyal/widgets/app_background.dart';

class AdminRecentUpdatesScreen extends StatefulWidget {
  const AdminRecentUpdatesScreen({super.key});

  @override
  State<AdminRecentUpdatesScreen> createState() =>
      _AdminRecentUpdatesScreenState();
}

class _AdminRecentUpdatesScreenState extends State<AdminRecentUpdatesScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();

  bool _isCheckingAccess = true;
  bool _isSaving = false;
  String? _editingUpdateId;
  String? _formError;
  String? _deletingUpdateId;

  @override
  void initState() {
    super.initState();
    _ensureAdminAccess();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _ensureAdminAccess() async {
    final restoredUser = await FirebaseService().restoreCurrentUser();
    final isAuthorizedAdmin = isAuthorizedDesktopAdminEmail(restoredUser?.email);

    if (!isAuthorizedAdmin) {
      await AdminSessionService.instance.clearAdminSession();
      if (!mounted) {
        return;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/admin-login', (route) => false);
      return;
    }

    await AdminSessionService.instance.setAdminLoggedIn(true);
    if (!mounted) {
      return;
    }

    setState(() {
      _isCheckingAccess = false;
    });
  }

  Future<void> _handleSave() async {
    if (_isSaving) {
      return;
    }

    FocusScope.of(context).unfocus();
    final wasEditing = _editingUpdateId != null;

    setState(() {
      _isSaving = true;
      _formError = null;
    });

    try {
      await FirebaseService().saveRecentUpdate(
        updateId: _editingUpdateId,
        title: _titleController.text,
        details: _detailsController.text,
      );

      _resetEditor();
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              wasEditing ? 'Recent update saved.' : 'Recent update published.',
            ),
          ),
        );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _formError = FirebaseService().describeFieldReportError(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _startEditing(RecentUpdate update) {
    setState(() {
      _editingUpdateId = update.id;
      _titleController.text = update.title;
      _detailsController.text = update.details;
      _formError = null;
    });
  }

  void _resetEditor() {
    setState(() {
      _editingUpdateId = null;
      _titleController.clear();
      _detailsController.clear();
      _formError = null;
    });
  }

  Future<void> _handleDelete(RecentUpdate update) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: desktopSurface,
          title: const Text(
            'Delete Update',
            style: TextStyle(color: desktopTextPrimary),
          ),
          content: Text(
            'Remove "${update.title}" from the mobile recent updates list?',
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
      _deletingUpdateId = update.id;
    });

    try {
      await FirebaseService().deleteRecentUpdate(update.id);
      if (_editingUpdateId == update.id) {
        _resetEditor();
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Recent update deleted.')),
        );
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
          _deletingUpdateId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.32,
        topColor: const Color(0xFF152131),
        bottomColor: desktopCanvas,
        child: SafeArea(
          child: _isCheckingAccess
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      desktopAccentBlue,
                    ),
                  ),
                )
              : Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1360),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isStacked = constraints.maxWidth < 1120;

                          if (isStacked) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const AdminDesktopNavigationPanel(
                                  currentSection: AdminDesktopSection.updates,
                                ),
                                const SizedBox(height: 22),
                                const _UpdatesPageHeader(),
                                const SizedBox(height: 22),
                                _UpdateComposerPanel(
                                  titleController: _titleController,
                                  detailsController: _detailsController,
                                  isSaving: _isSaving,
                                  editingUpdateId: _editingUpdateId,
                                  formError: _formError,
                                  onSave: _handleSave,
                                  onCancelEdit: _resetEditor,
                                ),
                                const SizedBox(height: 18),
                                _PublishedUpdatesPanel(
                                  deletingUpdateId: _deletingUpdateId,
                                  editingUpdateId: _editingUpdateId,
                                  onEdit: _startEditing,
                                  onDelete: _handleDelete,
                                ),
                              ],
                            );
                          }

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(
                                width: 292,
                                child: AdminDesktopNavigationPanel(
                                  currentSection: AdminDesktopSection.updates,
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const _UpdatesPageHeader(),
                                    const SizedBox(height: 22),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          flex: 5,
                                          child: _UpdateComposerPanel(
                                            titleController: _titleController,
                                            detailsController:
                                                _detailsController,
                                            isSaving: _isSaving,
                                            editingUpdateId: _editingUpdateId,
                                            formError: _formError,
                                            onSave: _handleSave,
                                            onCancelEdit: _resetEditor,
                                          ),
                                        ),
                                        const SizedBox(width: 18),
                                        Expanded(
                                          flex: 7,
                                          child: _PublishedUpdatesPanel(
                                            deletingUpdateId:
                                                _deletingUpdateId,
                                            editingUpdateId: _editingUpdateId,
                                            onEdit: _startEditing,
                                            onDelete: _handleDelete,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _UpdatesPageHeader extends StatelessWidget {
  const _UpdatesPageHeader();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 18,
      runSpacing: 18,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Recent Updates Manager',
                style: TextStyle(
                  color: desktopTextPrimary,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Publish alerts and response notes here, and they will appear in the mobile Recent Updates section automatically.',
                style: TextStyle(
                  color: desktopTextSecondary,
                  fontSize: 14,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Live Mobile Sync',
                style: TextStyle(
                  color: desktopAccentMint,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.35,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Updates save to Firestore and the mobile home screen reads them in real time.',
                style: TextStyle(
                  color: desktopTextSecondary,
                  fontSize: 12.5,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpdateComposerPanel extends StatelessWidget {
  const _UpdateComposerPanel({
    required this.titleController,
    required this.detailsController,
    required this.isSaving,
    required this.editingUpdateId,
    required this.formError,
    required this.onSave,
    required this.onCancelEdit,
  });

  final TextEditingController titleController;
  final TextEditingController detailsController;
  final bool isSaving;
  final String? editingUpdateId;
  final String? formError;
  final VoidCallback onSave;
  final VoidCallback onCancelEdit;

  @override
  Widget build(BuildContext context) {
    final isEditing = editingUpdateId != null;

    return _UpdatesPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Compose Update',
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isEditing
                ? 'Editing a published update. Save when your changes are ready.'
                : 'Write a title and optional details for the next mobile update.',
            style: const TextStyle(
              color: desktopTextSecondary,
              fontSize: 13,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          _UpdatesTextField(
            controller: titleController,
            label: 'Title',
            hintText: 'Flood warning in Obrero',
            enabled: !isSaving,
          ),
          const SizedBox(height: 14),
          _UpdatesTextField(
            controller: detailsController,
            label: 'Details',
            hintText:
                'Add context, road status, evacuation notes, or response instructions.',
            enabled: !isSaving,
            maxLines: 7,
          ),
          if (formError != null) ...[
            const SizedBox(height: 12),
            Text(
              formError!,
              style: const TextStyle(
                color: Color(0xFFFF9084),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF18202C),
                    disabledBackgroundColor: Colors.white.withValues(
                      alpha: 0.92,
                    ),
                    disabledForegroundColor: const Color(0xFF18202C),
                    elevation: 0,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: Color(0xFFD3D8DF)),
                    ),
                  ),
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF18202C),
                            ),
                          ),
                        )
                      : Icon(
                          isEditing
                              ? Icons.save_rounded
                              : Icons.publish_rounded,
                        ),
                  label: Text(
                    isEditing ? 'Save Changes' : 'Publish Update',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (isEditing) ...[
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: isSaving ? null : onCancelEdit,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: desktopTextPrimary,
                    minimumSize: const Size(0, 54),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PublishedUpdatesPanel extends StatelessWidget {
  const _PublishedUpdatesPanel({
    this.deletingUpdateId,
    this.editingUpdateId,
    this.onEdit,
    this.onDelete,
  });

  final String? deletingUpdateId;
  final String? editingUpdateId;
  final ValueChanged<RecentUpdate>? onEdit;
  final ValueChanged<RecentUpdate>? onDelete;

  @override
  Widget build(BuildContext context) {
    return _UpdatesPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Published Updates',
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'These entries are shown in the mobile Recent Updates list from newest to oldest.',
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 13,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          StreamBuilder<List<RecentUpdate>>(
            stream: FirebaseService().getRecentUpdates(limit: 25),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _UpdatesStatusCard(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not load updates',
                  message: FirebaseService().describeFieldReportError(
                    snapshot.error!,
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const _UpdatesStatusCard(
                  icon: Icons.sync_rounded,
                  title: 'Loading recent updates',
                  message:
                      'Checking Firestore for the latest mobile announcements.',
                );
              }

              final updates = snapshot.data ?? const <RecentUpdate>[];
              if (updates.isEmpty) {
                return const _UpdatesStatusCard(
                  icon: Icons.campaign_outlined,
                  title: 'No recent updates yet',
                  message:
                      'Publish your first update and it will appear on the mobile home screen.',
                );
              }

              return Column(
                children: [
                  for (var index = 0; index < updates.length; index++) ...[
                    _PublishedUpdateTile(
                      update: updates[index],
                      isEditing: editingUpdateId == updates[index].id,
                      isDeleting: deletingUpdateId == updates[index].id,
                      onEdit: onEdit == null ? null : () => onEdit!(updates[index]),
                      onDelete: onDelete == null
                          ? null
                          : () => onDelete!(updates[index]),
                    ),
                    if (index < updates.length - 1)
                      const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PublishedUpdateTile extends StatelessWidget {
  const _PublishedUpdateTile({
    required this.update,
    required this.isEditing,
    required this.isDeleting,
    this.onEdit,
    this.onDelete,
  });

  final RecentUpdate update;
  final bool isEditing;
  final bool isDeleting;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isEditing
              ? desktopAccentBlue.withValues(alpha: 0.36)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: desktopAccentAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: desktopAccentAmber,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      update.title,
                      style: const TextStyle(
                        color: desktopTextPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatAdminTimestamp(update.updatedAt),
                      style: const TextStyle(
                        color: desktopTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: isDeleting ? null : onEdit,
                style: OutlinedButton.styleFrom(
                  foregroundColor: desktopAccentBlue,
                  side: BorderSide(
                    color: desktopAccentBlue.withValues(alpha: 0.2),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Edit',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: isDeleting ? null : onDelete,
                tooltip: 'Delete update',
                icon: isDeleting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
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
                      ),
              ),
            ],
          ),
          if (update.hasDetails) ...[
            const SizedBox(height: 14),
            Text(
              update.details,
              style: const TextStyle(
                color: desktopTextSecondary,
                fontSize: 13.5,
                height: 1.55,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if ((update.authorEmail ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Published by ${update.authorEmail}',
              style: TextStyle(
                color: desktopTextSecondary.withValues(alpha: 0.78),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UpdatesStatusCard extends StatelessWidget {
  const _UpdatesStatusCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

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
      child: Column(
        children: [
          Icon(icon, color: desktopAccentBlue, size: 30),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: desktopTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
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

class _UpdatesTextField extends StatelessWidget {
  const _UpdatesTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.enabled,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final bool enabled;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final enabledBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
    );

    return TextField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines,
      minLines: maxLines == 1 ? 1 : 4,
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

class _UpdatesPanel extends StatelessWidget {
  const _UpdatesPanel({required this.child});

  final Widget child;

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
      child: child,
    );
  }
}

String _formatAdminTimestamp(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${months[date.month - 1]} ${date.day}, ${date.year}  $hour:$minute $period';
}
