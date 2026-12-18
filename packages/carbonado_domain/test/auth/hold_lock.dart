import 'dart:convert';
import 'dart:io';

// ---------------------------------------------------------------------------
// Second process for the lock tests of login_service_test.dart
// ---------------------------------------------------------------------------

const lockedReply = 'locked';
const busyReply = 'busy';

Future<void> main(List<String> args) async {
  final handle = File(args.single).openSync(mode: FileMode.append);
  try {
    handle.lockSync(FileLock.exclusive);
  } on FileSystemException {
    print(busyReply);
    return;
  }
  print(lockedReply);
  await stdin.transform(utf8.decoder).drain<void>();
}
