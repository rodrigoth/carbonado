// ---------------------------------------------------------------------------
// Changes of one version, written for the user
// ---------------------------------------------------------------------------

class ReleaseNotes {
  final String version;
  final List<String> changes;
  final bool hasNewDatabase;

  const ReleaseNotes({required this.version, required this.changes, this.hasNewDatabase = false});
}
