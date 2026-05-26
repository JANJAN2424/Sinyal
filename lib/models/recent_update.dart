class RecentUpdate {
  const RecentUpdate({
    required this.id,
    required this.title,
    required this.details,
    required this.updatedAt,
    this.authorEmail,
  });

  final String id;
  final String title;
  final String details;
  final DateTime updatedAt;
  final String? authorEmail;

  bool get hasDetails => details.trim().isNotEmpty;
}
