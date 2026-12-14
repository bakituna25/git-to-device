#!/usr/bin/env bash
# Installs a pinned Flutter SDK release and verifies its published SHA-256.
# Usage: install-flutter.sh <version> <sha256>
# Downloads only from Google's official Flutter release bucket.
set -euo pipefail

version="${1:?flutter version required}"
expected_sha256="${2:?sha256 required}"
archive="flutter_linux_${version}-stable.tar.xz"
url="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/${archive}"
dest="${RUNNER_TEMP:-/tmp}/flutter-sdk"

mkdir -p "$dest"
curl --fail --silent --show-error --location --retry 3 -o "$dest/$archive" "$url"
echo "${expected_sha256}  $dest/$archive" | sha256sum --check --strict
tar -xJf "$dest/$archive" -C "$dest"
rm "$dest/$archive"

# The SDK is a git checkout owned by the runner user; mark it safe for git.
git config --global --add safe.directory "$dest/flutter"

if [[ -n "${GITHUB_PATH:-}" ]]; then
  echo "$dest/flutter/bin" >> "$GITHUB_PATH"
fi
"$dest/flutter/bin/flutter" --disable-analytics
"$dest/flutter/bin/flutter" --version
