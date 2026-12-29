// ---------------------------------------------------------------------------
// Backup status: last backup, its file and the changes made after it
// ---------------------------------------------------------------------------

class BackupStatus {
  final int? savedMs;
  final String path;
  final bool fileExists;
  final bool hasChanges;

  const BackupStatus({required this.savedMs, required this.path, required this.fileExists, required this.hasChanges});

  bool get isBackedUp => fileExists && !hasChanges;
}
