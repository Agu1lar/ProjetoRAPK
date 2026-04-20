#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
SYMBOL_DIR="$ROOT_DIR/build/symbols"
mkdir -p "$SYMBOL_DIR"

echo "Building Flutter release APK with Dart obfuscation and split debug info..."
# Obfuscates Dart symbols; keep the produced symbols directory safe and out of repo
flutter build apk --release --obfuscate --split-debug-info="$SYMBOL_DIR"

echo "Build complete. Symbols saved to: $SYMBOL_DIR"
echo "Note: to sign the APK with your release keystore, set the following environment variables before running the script:"
echo "  RELEASE_KEYSTORE_PATH, RELEASE_KEYSTORE_PASSWORD, RELEASE_KEY_ALIAS, RELEASE_KEY_PASSWORD"
echo "If you want further binary protection (commercial), consider DexGuard or commercial packers."