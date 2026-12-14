#!/usr/bin/env bash
# Verifies a built APK against the values CI intended to produce.
# Usage:
#   verify-apk.sh <apk> <applicationId> <versionCode> <versionName> <commitSha> <expectedCertSha256>
# expectedCertSha256 may be colon-separated (keytool style) or plain hex.
# Prints the signing certificate SHA-256 (lowercase hex) as the last line.
set -euo pipefail

apk="${1:?apk}"; want_pkg="${2:?pkg}"; want_vc="${3:?versionCode}"
want_vn="${4:?versionName}"; want_sha="${5:?commit}"; want_cert_raw="${6:-}"

if [[ -z "$want_cert_raw" ]]; then
  echo "::error::Expected signing certificate SHA-256 is not configured (repository variable G2D_EXPECTED_CERT_SHA256)." >&2
  exit 1
fi
want_cert="$(echo "$want_cert_raw" | tr -d ':[:space:]' | tr 'A-F' 'a-f')"

: "${ANDROID_HOME:?ANDROID_HOME must point to an Android SDK}"
bt="$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort -V | tail -n 1)"
aapt2="$ANDROID_HOME/build-tools/$bt/aapt2"
apksigner="$ANDROID_HOME/build-tools/$bt/apksigner"
echo "Using build-tools $bt" >&2

fail() { echo "::error::$*" >&2; exit 1; }

# 1. Package identity and version.
badging="$("$aapt2" dump badging "$apk")"
pkg_line="$(grep -m1 '^package:' <<<"$badging")"
got_pkg="$(sed -E "s/.* name='([^']*)'.*/\1/" <<<"$pkg_line")"
got_vc="$(sed -E "s/.* versionCode='([^']*)'.*/\1/" <<<"$pkg_line")"
got_vn="$(sed -E "s/.* versionName='([^']*)'.*/\1/" <<<"$pkg_line")"
[[ "$got_pkg" == "$want_pkg" ]] || fail "applicationId $got_pkg != $want_pkg"
[[ "$got_vc" == "$want_vc" ]] || fail "versionCode $got_vc != $want_vc"
[[ "$got_vn" == "$want_vn" ]] || fail "versionName $got_vn != $want_vn"
echo "Package OK: $got_pkg $got_vn ($got_vc)" >&2

# 2. Commit recorded in the APK manifest.
manifest_tree="$("$aapt2" dump xmltree --file AndroidManifest.xml "$apk")"
got_sha="$(grep -A2 'dev.g2d.COMMIT_SHA' <<<"$manifest_tree" | grep -oE '[0-9a-f]{40}' | head -n 1 || true)"
[[ "$got_sha" == "$want_sha" ]] || fail "manifest commit '$got_sha' != $want_sha"
echo "Manifest commit OK: $got_sha" >&2

# 3. Commit compiled into the Dart AOT snapshot (informational: the string is
#    expected to be present but the snapshot format is not a stable contract).
if unzip -p "$apk" 'lib/arm64-v8a/libapp.so' 2>/dev/null | grep -aqF "$want_sha"; then
  echo "Dart snapshot contains commit: yes" >&2
else
  echo "::warning::Commit SHA string not found in lib/arm64-v8a/libapp.so; manifest check above is authoritative." >&2
fi

# 4. Signature: must verify, exactly one signer, matching the expected certificate.
certs="$("$apksigner" verify --verbose --print-certs "$apk")"
grep -q '^Verifies$' <<<"$certs" || fail "apksigner verification failed"
signers="$(grep -cE '^Signer #[0-9]+ certificate SHA-256 digest:' <<<"$certs" || true)"
[[ "$signers" == "1" ]] || fail "expected exactly 1 signer, found $signers"
got_cert="$(grep -E '^Signer #1 certificate SHA-256 digest:' <<<"$certs" | awk '{print $NF}' | tr 'A-F' 'a-f')"
[[ "$got_cert" == "$want_cert" ]] || fail "signing certificate $got_cert != expected $want_cert"
grep -E '^Verified using v[0-9]+ scheme' <<<"$certs" >&2 || true
echo "Signing certificate OK" >&2

echo "$got_cert"
