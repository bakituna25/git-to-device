# Progress

Only verified results are recorded here. "Not run" means not executed; it is
never counted as passed.

## Current milestone: M00 — Git-to-Device proof of concept

**Status: PARTIAL** (2026-12-14). Code, CI and documentation are in place and
local checks pass. CI, signing and the physical device test have not run
because no GitHub repository exists for the project yet and no signing
credentials are configured.

### Environment used

- Cloud Linux container, no Android SDK (`dl.google.com` blocked by the
  network policy), no physical device.
- Flutter 3.50.3 stable (Dart 3.14.3), downloaded from Google's release
  bucket; archive SHA-256 verified against `releases_linux.json`.
- OpenJDK 21.0.13 (system); CI is configured for Temurin 17.
- No GitHub repository for G2D in the owner's account; work is a local Git
  repository only. Nothing was pushed or published.

### Verified locally (2026-12-14)

| Command (working directory) | Exit | Result |
| --- | --- | --- |
| `flutter pub get --enforce-lockfile` (examples/flutter-demo) | 0 | OK |
| `dart format --output=none --set-exit-if-changed lib test` (examples/flutter-demo) | 0 | 0 files changed |
| `flutter analyze` (examples/flutter-demo) | 0 | No issues found |
| `flutter test` (examples/flutter-demo) | 0 | 4/4 passed |
| `python3 -m unittest discover scripts/ci/tests` (root) | 0 | 4/4 passed (incl. JSON Schema validation) |
| `actionlint` 1.7.12 (root) | 0 | No findings |
| `shellcheck scripts/ci/*.sh` (root) | 0 | No findings |
| `verify-apk.sh` against stub `aapt2`/`apksigner` (ad hoc, not committed) | 0 / 1 | Accepts matching APK data; rejects wrong certificate, commit, versionCode and missing expected certificate |

### Not run / unverified

| Check | Status | Reason |
| --- | --- | --- |
| Android release APK compiles | NOT RUN | No Android SDK in the container |
| CI workflows on GitHub | NOT RUN | No repository; no push authorized |
| Signed APK with persistent key | NOT RUN | Signing secrets not configured |
| APK ↔ commit correspondence (aapt2) | NOT RUN | Needs CI run |
| Two consecutive builds: same signer, increasing versionCode | NOT RUN | Needs two CI runs |
| Release manifest accuracy on a real APK | NOT RUN | Needs CI run |
| Physical device update without a computer | **PENDING** | No physical device available to this session |
| Data preservation across update | **PENDING** | Depends on device test |

### Cost

Actual additional expenses: $0. No paid services, runners or APIs were used
or configured.

## Next milestone

M01 — Universal build core. Not started.
