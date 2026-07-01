#!/bin/bash
# Builds ScreenIntelMac.app for direct-download distribution: compiles with
# Swift Package Manager, hand-assembles the .app bundle (SPM has no notion
# of an app bundle), and ad-hoc code-signs it so the Screen Recording grant
# persists across launches.
set -euo pipefail

CONFIGURATION="${1:-release}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PRODUCT_NAME="ScreenIntelMac"
APP_NAME="${PRODUCT_NAME}.app"
DIST_DIR="${ROOT_DIR}/dist"
APP_DIR="${DIST_DIR}/${APP_NAME}"

echo "==> Building ${PRODUCT_NAME} (${CONFIGURATION})"
cd "${ROOT_DIR}"
swift build -c "${CONFIGURATION}"

BINARY_PATH="$(swift build -c "${CONFIGURATION}" --show-bin-path)/${PRODUCT_NAME}"
if [ ! -f "${BINARY_PATH}" ]; then
  echo "error: expected binary not found at ${BINARY_PATH}" >&2
  exit 1
fi

echo "==> Assembling ${APP_NAME}"
rm -rf "${APP_DIR}"
mkdir -p "${APP_DIR}/Contents/MacOS"
cp "${BINARY_PATH}" "${APP_DIR}/Contents/MacOS/${PRODUCT_NAME}"
cp "${ROOT_DIR}/Resources/Info.plist" "${APP_DIR}/Contents/Info.plist"

echo "==> Ad-hoc code-signing (required for Screen Recording grants to persist)"
codesign --force --deep --sign - \
  --entitlements "${ROOT_DIR}/Resources/ScreenIntelMac.entitlements" \
  "${APP_DIR}"

echo "==> Done: ${APP_DIR}"
