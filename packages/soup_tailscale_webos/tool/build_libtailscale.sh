#!/usr/bin/env bash
# Cross-compiles libtailscale.so for LG webOS TVs (32-bit ARM, Cortex-A9)
# with the webOS NDK. Runs inside the soup-flutter-webos container; see
# `task v2:webos:tailscale`. Same sources as soup_tailscale's Android build
# hook, which flutter-webOS never runs.
set -euo pipefail

package=$(cd "$(dirname "$0")/.." && pwd)
tailscale=$(cd "$package/../soup_tailscale" && pwd)
source=$tailscale/third_party/libtailscale
output=${1:-$package/webos/prebuilt/libtailscale.so}

if [ ! -f "$source/go.mod" ]; then
  echo "libtailscale source is missing. Run" \
    "\`git submodule update --init --recursive\` from the Soup repository." >&2
  exit 1
fi

# shellcheck disable=SC1090
. "$WEBOS_FLUTTER_NDK_ENV"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$source"/{go.mod,go.sum,tailscale.go,tailscale.c,tailscale.h} \
  "$tailscale"/native/*.go "$work"/

mkdir -p "$(dirname "$output")"
# The NDK's $CC carries the TV ABI (-mcpu=cortex-a9 -mfloat-abi=softfp) and
# sysroot; GOARM=7 matches it for Go's own code.
(
  cd "$work"
  CGO_ENABLED=1 GOOS=linux GOARCH=arm GOARM=7 CC="$CC" \
    CGO_CFLAGS="-O2" CGO_LDFLAGS="-Wl,-z,relro,-z,now" \
    go build -trimpath -buildvcs=false -ldflags='-s -w' \
      -buildmode=c-shared -o "$work/libtailscale.so" .
)
"$STRIP" --strip-unneeded "$work/libtailscale.so"
mv "$work/libtailscale.so" "$output"
echo "Built $output"
