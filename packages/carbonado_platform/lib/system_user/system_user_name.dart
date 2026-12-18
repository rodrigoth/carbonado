import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

// ---------------------------------------------------------------------------
// Name of the logged-in system user
// ---------------------------------------------------------------------------

abstract final class SystemUserName {
  static const _userVariable = 'USERNAME';
  static const _netApiLibrary = 'netapi32.dll';
  static const _userInfoLevel = 10;
  static const _success = 0;

  static String read() {
    final login = Platform.environment[_userVariable] ?? '';
    final fullName = _readFullName(login);
    return fullName.isEmpty ? login : fullName;
  }

  static String _readFullName(String login) {
    try {
      final library = DynamicLibrary.open(_netApiLibrary);
      final getInfo = library.lookupFunction<_NetUserGetInfoNative, _NetUserGetInfo>('NetUserGetInfo');
      final freeBuffer = library.lookupFunction<_NetApiBufferFreeNative, _NetApiBufferFree>('NetApiBufferFree');

      final user = login.toNativeUtf16();
      final buffer = calloc<Pointer<_UserInfo10>>();
      try {
        if (getInfo(nullptr, user, _userInfoLevel, buffer) != _success) return '';
        final fullName = buffer.value.ref.fullName.toDartString().trim();
        freeBuffer(buffer.value.cast());
        return fullName;
      } finally {
        calloc
          ..free(user)
          ..free(buffer);
      }
    } on ArgumentError {
      return '';
    }
  }
}

// ---------------------------------------------------------------------------
// netapi32 bindings
// ---------------------------------------------------------------------------

final class _UserInfo10 extends Struct {
  external Pointer<Utf16> name;
  external Pointer<Utf16> comment;
  external Pointer<Utf16> userComment;
  external Pointer<Utf16> fullName;
}

typedef _NetUserGetInfoNative = Uint32 Function(
  Pointer<Utf16> serverName,
  Pointer<Utf16> userName,
  Uint32 level,
  Pointer<Pointer<_UserInfo10>> buffer,
);
typedef _NetUserGetInfo = int Function(
  Pointer<Utf16> serverName,
  Pointer<Utf16> userName,
  int level,
  Pointer<Pointer<_UserInfo10>> buffer,
);
typedef _NetApiBufferFreeNative = Uint32 Function(Pointer<Void> buffer);
typedef _NetApiBufferFree = int Function(Pointer<Void> buffer);
