// ---------------------------------------------------------------------------
// Result of one sync
// ---------------------------------------------------------------------------

class SyncReport {
  final int receivedChanges;
  final int sentChanges;

  const SyncReport({required this.receivedChanges, required this.sentChanges});
}
