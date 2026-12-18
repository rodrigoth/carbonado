// ---------------------------------------------------------------------------
// Cancel request for a running sync
// ---------------------------------------------------------------------------

class SyncCancel {
  bool _requested = false;

  bool get requested => _requested;

  void request() => _requested = true;
}
