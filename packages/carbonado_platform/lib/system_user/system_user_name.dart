import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

// ---------------------------------------------------------------------------
// Name of the logged-in system user
// ---------------------------------------------------------------------------

abstract final class SystemUserName {
  static const _windowsUserVariable = 'USERNAME';
  static const _linuxUserVariable = 'USER';
  static const _netApiLibrary = 'netapi32.dll';
  static const _userInfoLevel = 10;
  static const _success = 0;
  static const _cLibrary = 'libc.so.6';
  static const _commentSeparator = ',';

  static String read() {
    final login = Platform.environment[Platform.isWindows ? _windowsUserVariable : _linuxUserVariable] ?? '';
    final fullName = Platform.isWindows ? _readWindowsFullName(login) : _readLinuxFullName(login);
    return fullName.isEmpty ? login : fullName;
  }

  static String _readWindowsFullName(String login) {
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

  static String _readLinuxFullName(String login) {
    final library = DynamicLibrary.open(_cLibrary);
    final getUser = library.lookupFunction<_GetPwNamNative, _GetPwNam>('getpwnam');

    final user = login.toNativeUtf8();
    try {
      final entry = getUser(user);
      if (entry == nullptr) return '';
      return entry.ref.comment.toDartString().split(_commentSeparator).first.trim();
    } finally {
      malloc.free(user);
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

// ---------------------------------------------------------------------------
// libc bindings
// ---------------------------------------------------------------------------

final class _Passwd extends Struct {
  external Pointer<Utf8> name;
  external Pointer<Utf8> password;
  @Uint32()
  external int userId;
  @Uint32()
  external int groupId;
  external Pointer<Utf8> comment;
  external Pointer<Utf8> homeDirectory;
  external Pointer<Utf8> shell;
}

typedef _GetPwNamNative = Pointer<_Passwd> Function(Pointer<Utf8> userName);
typedef _GetPwNam = Pointer<_Passwd> Function(Pointer<Utf8> userName);
