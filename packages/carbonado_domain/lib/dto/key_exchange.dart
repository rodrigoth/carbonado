// ---------------------------------------------------------------------------
// Result of a key exchange with the server
// ---------------------------------------------------------------------------

class KeyExchange {
  final int sentCount;
  final Set<String> serverMacs;

  const KeyExchange({required this.sentCount, required this.serverMacs});
}
