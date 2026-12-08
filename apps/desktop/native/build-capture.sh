#!/usr/bin/env bash
# Build the macOS uncompressed-capture helper.
#
# Prefers a universal (arm64 + x86_64) binary so the helper works in both the
# x64 and arm64 installer we ship (a host-arch-only helper would be the wrong
# architecture inside the other package). Falls back to the host arch when
# cross-compiling is not possible (e.g. incomplete SDK).
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v swiftc >/dev/null 2>&1; then
  echo "[capture] swiftc not found; build it on macOS with Xcode command line tools" >&2
  exit 1
fi

OUT_DIR="../resources"
OUT="$OUT_DIR/nanokvm-capture"
mkdir -p "$OUT_DIR"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

SDK="$(xcrun --sdk macosx --show-sdk-path 2>/dev/null || true)"

compile() {
  local arch="$1" out="$2"
  if [ -n "$SDK" ]; then
    swiftc -O -sdk "$SDK" -target "${arch}-apple-macos12" -o "$out" nanokvm-capture.swift
  else
    swiftc -O -target "${arch}-apple-macos12" -o "$out" nanokvm-capture.swift
  fi
}

if compile arm64 "$TMP_DIR/arm64" && compile x86_64 "$TMP_DIR/x86_64"; then
  lipo -create -output "$OUT" "$TMP_DIR/arm64" "$TMP_DIR/x86_64"
  echo "[capture] built universal helper: $OUT"
else
  if [ "${REQUIRE_UNIVERSAL:-0}" = "1" ]; then
    echo "[capture] ERROR: universal helper required but cross-arch build failed" >&2
    exit 1
  fi
  echo "[capture] universal build unavailable; building for host architecture" >&2
  swiftc -O -o "$OUT" nanokvm-capture.swift
  echo "[capture] built host helper: $OUT"
fi

chmod +x "$OUT"
