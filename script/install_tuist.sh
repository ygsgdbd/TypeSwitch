#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
VERSION=$(tr -d '[:space:]' < "${ROOT_DIR}/.tuist-version")
EXPECTED_SHA256=$(tr -d '[:space:]' < "${ROOT_DIR}/.tuist-checksum")
INSTALL_ROOT="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/tuist-${VERSION}"
ARCHIVE="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/tuist-${VERSION}.zip"
DOWNLOAD_URL="https://github.com/tuist/tuist/releases/download/${VERSION}/tuist.zip"

mkdir -p "$INSTALL_ROOT"
curl -fsSL "$DOWNLOAD_URL" -o "$ARCHIVE"
ACTUAL_SHA256=$(shasum -a 256 "$ARCHIVE" | awk '{print $1}')
if [[ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]]; then
    echo "Tuist checksum mismatch." >&2
    echo "Expected: $EXPECTED_SHA256" >&2
    echo "Actual:   $ACTUAL_SHA256" >&2
    exit 1
fi

unzip -q -o "$ARCHIVE" tuist -d "$INSTALL_ROOT"
chmod +x "$INSTALL_ROOT/tuist"
echo "$INSTALL_ROOT" >> "${GITHUB_PATH:?GITHUB_PATH must be set by GitHub Actions}"
"$INSTALL_ROOT/tuist" version
