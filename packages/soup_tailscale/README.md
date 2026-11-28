# soup_tailscale

Dart FFI adapter (Android and LG webOS) for the pinned upstream
`tailscale/libtailscale` source. It owns the embedded node lifecycle and exposes the authenticated
loopback SOCKS5 endpoint used by Soup.

## Native build

Flutter's native-assets build hook invokes Go with the NDK compiler selected by
Flutter, produces `libtailscale.so`, strips it, and bundles it into the APK.
The upstream submodule is pinned by the parent repository.

Android does not permit sandboxed Go code to enumerate interfaces through
netlink. `native/soup_interfaces_android.go` registers the supported Tailscale
interface getter, populated through the app's Java `NetworkInterface` bridge
(`native/soup_interfaces.go`, which also places native log state inside the
app-owned support directory).

flutter-webOS never runs this hook. For webOS, `packages/soup_tailscale_webos`
cross-compiles the same sources (`task v2:webos:tailscale`) and bundles
`libtailscale.so` into the IPK; on every platform but Android the bindings open
it from the bundle's `lib/` with `DynamicLibrary.open` instead of the native
asset. There `native/soup_interfaces_linux.go` keeps Go's own netlink interface
list when the sandbox allows it, and otherwise uses the list the app pushes
from `ioNetworkInterfacesJson()` (`dart:io`).

## Registration lifecycle

The adapter starts a non-ephemeral node with `tailscale_start`, obtains the
authenticated loopback LocalAPI endpoint, and supports two registration paths:

- Interactive registration requests a Tailscale HTTPS authorization URL,
  reports it to the app for QR/browser presentation, and monitors `NeedsLogin`,
  `NeedsMachineAuth`, and `Running` states until the node is usable.
- Auth-key registration passes a trimmed one-time key directly to the native
  node. The package does not retain or persist the key.

Both paths can be cancelled safely and produce the same authenticated SOCKS5
proxy after connection. Persistent node state lives in the host-provided private
directory, allowing `restore()` to reconnect without another registration when
the state remains valid.

Soup's Android onboarding exposes only interactive QR sign-in, and starts this
adapter only when Tailscale is selected. The auth-key API remains available to
other hosts of this package.

```sh
flutter analyze
flutter test
```
