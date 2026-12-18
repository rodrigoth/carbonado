// ---------------------------------------------------------------------------
// Result of a repair or a full check of the server files
// ---------------------------------------------------------------------------

class StorageReport {
  final int checkedBlocks;
  final int uploadedBlocks;
  final int writtenHeads;
  final int notRepairedBlocks;

  const StorageReport({
    required this.checkedBlocks,
    required this.uploadedBlocks,
    required this.writtenHeads,
    required this.notRepairedBlocks,
  });
}
