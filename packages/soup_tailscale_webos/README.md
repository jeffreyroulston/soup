# soup_tailscale_webos

webOS FFI plugin that ships `soup_tailscale`'s `libtailscale.so` in Soup's
IPK. flutter-webOS doesn't run Dart build hooks, so the native asset
`soup_tailscale` builds for Android never reaches the TV.

- `tool/build_libtailscale.sh` cross-compiles the same libtailscale sources
  with Go and the webOS NDK (32-bit ARM, Cortex-A9, `softfp`) into
  `webos/prebuilt/libtailscale.so`. Run it through `task v2:webos:tailscale`
  (part of `task v2:webos:build` and `task v2:webos:run`), which runs it in
  the `soup-flutter-webos` container.
- `webos/CMakeLists.txt` lists that file in `bundled_libraries`, which
  flutter-webOS installs into the IPK's `lib/`.
- `soup_tailscale` opens it there with `DynamicLibrary.open` on every platform
  but Android.

The package has no Dart code; Android and other platforms ignore it.
