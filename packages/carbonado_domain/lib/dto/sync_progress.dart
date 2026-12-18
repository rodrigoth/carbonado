// ---------------------------------------------------------------------------
// Progress of a sync, a repair or a full check
// ---------------------------------------------------------------------------

enum SyncStep { keys, heads, download, upload, repair, check }

typedef SyncProgressListener = void Function(SyncProgress progress);

class SyncProgress {
  final SyncStep step;
  final int done;
  final int total;

  const SyncProgress({required this.step, this.done = 0, this.total = 0});
}
