import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

// Android gets libtailscale as a native asset from hook/build.dart, bound
// through the `@Native` externals at the bottom of this file. flutter-webOS
// never runs Dart build hooks, so there are no native-asset mappings on the
// TV: the soup_tailscale_webos plugin bundles the library into the IPK's
// lib/ instead, and every non-Android platform opens it from there.
final _TailscaleLibrary? _library = Platform.isAndroid
    ? null
    : _TailscaleLibrary(_openBundledLibrary());

DynamicLibrary _openBundledLibrary() {
  const name = 'libtailscale.so';
  // Open by path: the runner's RUNPATH ($ORIGIN/lib) only applies to its own
  // dependencies, not to libraries the engine dlopens on Dart's behalf.
  final bundled = '${File(Platform.resolvedExecutable).parent.path}/lib/$name';
  if (File(bundled).existsSync()) return DynamicLibrary.open(bundled);
  return DynamicLibrary.open(name);
}

int tailscaleSetInterfaces(Pointer<Utf8> interfacesJson) =>
    _library?.setInterfaces(interfacesJson) ??
    _assetSetInterfaces(interfacesJson);

int tailscaleSetLogsDirectory(Pointer<Utf8> directory) =>
    _library?.setLogsDirectory(directory) ?? _assetSetLogsDirectory(directory);

int tailscaleNew() => _library?.newServer() ?? _assetNew();

int tailscaleStart(int server) =>
    _library?.start(server) ?? _assetStart(server);

int tailscaleUp(int server) => _library?.up(server) ?? _assetUp(server);

int tailscaleClose(int server) =>
    _library?.close(server) ?? _assetClose(server);

int tailscaleSetDirectory(int server, Pointer<Utf8> directory) =>
    _library?.setDirectory(server, directory) ??
    _assetSetDirectory(server, directory);

int tailscaleSetHostname(int server, Pointer<Utf8> hostname) =>
    _library?.setHostname(server, hostname) ??
    _assetSetHostname(server, hostname);

int tailscaleSetAuthKey(int server, Pointer<Utf8> authKey) =>
    _library?.setAuthKey(server, authKey) ?? _assetSetAuthKey(server, authKey);

int tailscaleSetEphemeral(int server, int ephemeral) =>
    _library?.setEphemeral(server, ephemeral) ??
    _assetSetEphemeral(server, ephemeral);

int tailscaleSetLogFileDescriptor(int server, int fileDescriptor) =>
    _library?.setLogFileDescriptor(server, fileDescriptor) ??
    _assetSetLogFileDescriptor(server, fileDescriptor);

int tailscaleGetIps(int server, Pointer<Utf8> output, int outputLength) =>
    _library?.getIps(server, output, outputLength) ??
    _assetGetIps(server, output, outputLength);

int tailscaleLoopback(
  int server,
  Pointer<Utf8> addressOutput,
  int addressLength,
  Pointer<Utf8> proxyCredentialOutput,
  Pointer<Utf8> localApiCredentialOutput,
) =>
    _library?.loopback(
      server,
      addressOutput,
      addressLength,
      proxyCredentialOutput,
      localApiCredentialOutput,
    ) ??
    _assetLoopback(
      server,
      addressOutput,
      addressLength,
      proxyCredentialOutput,
      localApiCredentialOutput,
    );

int tailscaleErrorMessage(int server, Pointer<Utf8> output, int outputLength) =>
    _library?.errorMessage(server, output, outputLength) ??
    _assetErrorMessage(server, output, outputLength);

typedef _StringCall = Int32 Function(Pointer<Utf8>);
typedef _DartStringCall = int Function(Pointer<Utf8>);
typedef _ServerCall = Int32 Function(Int32);
typedef _DartServerCall = int Function(int);
typedef _ServerStringCall = Int32 Function(Int32, Pointer<Utf8>);
typedef _DartServerStringCall = int Function(int, Pointer<Utf8>);
typedef _ServerIntCall = Int32 Function(Int32, Int32);
typedef _DartServerIntCall = int Function(int, int);
typedef _ServerOutputCall = Int32 Function(Int32, Pointer<Utf8>, Size);
typedef _DartServerOutputCall = int Function(int, Pointer<Utf8>, int);
typedef _LoopbackCall =
    Int32 Function(Int32, Pointer<Utf8>, Size, Pointer<Utf8>, Pointer<Utf8>);
typedef _DartLoopbackCall =
    int Function(int, Pointer<Utf8>, int, Pointer<Utf8>, Pointer<Utf8>);

/// The same symbols as the `@Native` externals, looked up in a library
/// opened at runtime.
final class _TailscaleLibrary {
  _TailscaleLibrary(DynamicLibrary library)
    : setInterfaces = library.lookupFunction<_StringCall, _DartStringCall>(
        'SoupSetInterfaces',
      ),
      setLogsDirectory = library.lookupFunction<_StringCall, _DartStringCall>(
        'SoupSetLogsDirectory',
      ),
      newServer = library.lookupFunction<Int32 Function(), int Function()>(
        'tailscale_new',
      ),
      start = library.lookupFunction<_ServerCall, _DartServerCall>(
        'tailscale_start',
      ),
      up = library.lookupFunction<_ServerCall, _DartServerCall>('tailscale_up'),
      close = library.lookupFunction<_ServerCall, _DartServerCall>(
        'tailscale_close',
      ),
      setDirectory = library
          .lookupFunction<_ServerStringCall, _DartServerStringCall>(
            'tailscale_set_dir',
          ),
      setHostname = library
          .lookupFunction<_ServerStringCall, _DartServerStringCall>(
            'tailscale_set_hostname',
          ),
      setAuthKey = library
          .lookupFunction<_ServerStringCall, _DartServerStringCall>(
            'tailscale_set_authkey',
          ),
      setEphemeral = library.lookupFunction<_ServerIntCall, _DartServerIntCall>(
        'tailscale_set_ephemeral',
      ),
      setLogFileDescriptor = library
          .lookupFunction<_ServerIntCall, _DartServerIntCall>(
            'tailscale_set_logfd',
          ),
      getIps = library.lookupFunction<_ServerOutputCall, _DartServerOutputCall>(
        'tailscale_getips',
      ),
      loopback = library.lookupFunction<_LoopbackCall, _DartLoopbackCall>(
        'tailscale_loopback',
      ),
      errorMessage = library
          .lookupFunction<_ServerOutputCall, _DartServerOutputCall>(
            'tailscale_errmsg',
          );

  final _DartStringCall setInterfaces;
  final _DartStringCall setLogsDirectory;
  final int Function() newServer;
  final _DartServerCall start;
  final _DartServerCall up;
  final _DartServerCall close;
  final _DartServerStringCall setDirectory;
  final _DartServerStringCall setHostname;
  final _DartServerStringCall setAuthKey;
  final _DartServerIntCall setEphemeral;
  final _DartServerIntCall setLogFileDescriptor;
  final _DartServerOutputCall getIps;
  final _DartLoopbackCall loopback;
  final _DartServerOutputCall errorMessage;
}

const _assetId = 'package:soup_tailscale/libtailscale.dart';

@Native<Int32 Function(Pointer<Utf8>)>(
  symbol: 'SoupSetInterfaces',
  assetId: _assetId,
)
external int _assetSetInterfaces(Pointer<Utf8> interfacesJson);

@Native<Int32 Function(Pointer<Utf8>)>(
  symbol: 'SoupSetLogsDirectory',
  assetId: _assetId,
)
external int _assetSetLogsDirectory(Pointer<Utf8> directory);

@Native<Int32 Function()>(symbol: 'tailscale_new', assetId: _assetId)
external int _assetNew();

@Native<Int32 Function(Int32)>(symbol: 'tailscale_start', assetId: _assetId)
external int _assetStart(int server);

@Native<Int32 Function(Int32)>(symbol: 'tailscale_up', assetId: _assetId)
external int _assetUp(int server);

@Native<Int32 Function(Int32)>(symbol: 'tailscale_close', assetId: _assetId)
external int _assetClose(int server);

@Native<Int32 Function(Int32, Pointer<Utf8>)>(
  symbol: 'tailscale_set_dir',
  assetId: _assetId,
)
external int _assetSetDirectory(int server, Pointer<Utf8> directory);

@Native<Int32 Function(Int32, Pointer<Utf8>)>(
  symbol: 'tailscale_set_hostname',
  assetId: _assetId,
)
external int _assetSetHostname(int server, Pointer<Utf8> hostname);

@Native<Int32 Function(Int32, Pointer<Utf8>)>(
  symbol: 'tailscale_set_authkey',
  assetId: _assetId,
)
external int _assetSetAuthKey(int server, Pointer<Utf8> authKey);

@Native<Int32 Function(Int32, Int32)>(
  symbol: 'tailscale_set_ephemeral',
  assetId: _assetId,
)
external int _assetSetEphemeral(int server, int ephemeral);

@Native<Int32 Function(Int32, Int32)>(
  symbol: 'tailscale_set_logfd',
  assetId: _assetId,
)
external int _assetSetLogFileDescriptor(int server, int fileDescriptor);

@Native<Int32 Function(Int32, Pointer<Utf8>, Size)>(
  symbol: 'tailscale_getips',
  assetId: _assetId,
)
external int _assetGetIps(int server, Pointer<Utf8> output, int outputLength);

@Native<
  Int32 Function(Int32, Pointer<Utf8>, Size, Pointer<Utf8>, Pointer<Utf8>)
>(symbol: 'tailscale_loopback', assetId: _assetId)
external int _assetLoopback(
  int server,
  Pointer<Utf8> addressOutput,
  int addressLength,
  Pointer<Utf8> proxyCredentialOutput,
  Pointer<Utf8> localApiCredentialOutput,
);

@Native<Int32 Function(Int32, Pointer<Utf8>, Size)>(
  symbol: 'tailscale_errmsg',
  assetId: _assetId,
)
external int _assetErrorMessage(
  int server,
  Pointer<Utf8> output,
  int outputLength,
);
