#!/usr/bin/env bash
# Build the optional mouse_hook N-API addon used by macOS side-button forwarding.
#
# This is optional: without the .node file the app just disables side-button
# forwarding. Building requires Xcode command line tools + network access for
# node-addon-api (first run only).
set -euo pipefail

cd "$(dirname "$0")"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "[mouse-hook] skipped: macOS only" >&2
  exit 0
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "[mouse-hook] skipped: Xcode command line tools not installed" >&2
  exit 0
fi

npm install --ignore-scripts

# node-gyp expects x64/arm64 naming; uname reports x86_64 for Intel.
ARCH="$(uname -m)"
[ "$ARCH" = "x86_64" ] && ARCH="x64"

ELECTRON_VERSION="$(node -p "require('../../../node_modules/electron/package.json').version")"

npx node-gyp rebuild \
  --target="$ELECTRON_VERSION" \
  --arch="$ARCH" \
  --dist-url=https://electronjs.org/headers

mkdir -p ../../resources/native
cp build/Release/mouse_hook.node ../../resources/native/
echo "[mouse-hook] built: resources/native/mouse_hook.node"
