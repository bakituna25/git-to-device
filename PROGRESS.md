# Progress

Only verified results are recorded here. "Not run" means not executed; it is
never counted as passed.

## Current milestone: M00 — Git-to-Device proof of concept

**Status: PARTIAL** (updated 2026-12-14, M00.1). Source is on GitHub and
the untrusted validation workflow passes on GitHub-hosted runners, including
an Android debug APK build. The signed release build and the physical device
test have not run because signing credentials are not configured yet.

### Repository

- Remote: https://github.com/bakituna25/git-to-device (public, license
  detected by GitHub as MIT).
- Pushed `main` with commits `9209d34`, `4c475d8`, `9fd0b24` (and this
  PROGRESS update). No releases or APKs published.
- Pre-push review: no keystores, key files, `.env`, `local.properties`,
  tokens, private keys or personal paths/emails in tracked files or history.
  Commit author uses the GitHub noreply address.

### Verified on GitHub Actions

| Run | Commit | Result |
| --- | --- | --- |
| [Validate #49255123719](https://github.com/bakituna25/git-to-device/actions/runs/49255123719) | `4c475d8` | FAILED at "Build debug APK": the release signing guard threw during Gradle configuration and blocked debug builds too. Fixed in `9fd0b24`. |
| [Validate #49255974711](https://github.com/bakituna25/git-to-device/actions/runs/49255974711) | `9fd0b24` | PASSED (6 min): CI script tests, pinned Flutter install with SHA-256 check, format, analyze, tests, `flutter build apk --debug` (built `app-debug.apk`), and a release build without the keystore was refused with the expected error. |
| Android release (push events) | `4c475d8`, `9fd0b24` | SKIPPED by design: `G2D_AUTO_PUBLISH` is unset. |

Both workflows are listed as active on GitHub. Runner used: `ubuntu-24.04`
(standard GitHub-hosted, free for public repositories).

### Verified locally (2026-12-14, M00)

| Command (working directory) | Exit | Result |
| --- | --- | --- |
| `flutter pub get --enforce-lockfile` (examples/flutter-demo) | 0 | OK |
| `dart format --output=none --set-exit-if-changed lib test` (examples/flutter-demo) | 0 | 0 files changed |
| `flutter analyze` (examples/flutter-demo) | 0 | No issues found |
| `flutter test` (examples/flutter-demo) | 0 | 4/4 passed |
| `python3 -m unittest discover scripts/ci/tests` (root) | 0 | 4/4 passed (incl. JSON Schema validation) |
| `actionlint` 1.7.12 (root) | 0 | No findings |
| `shellcheck scripts/ci/*.sh` (root) | 0 | No findings |
| `verify-apk.sh` against stub `aapt2`/`apksigner` (ad hoc, not committed) | 0 / 1 | Accepts matching data; rejects wrong certificate, commit, versionCode and missing expected certificate |

### Not run / unverified

| Check | Status | Reason |
| --- | --- | --- |
| Signed release APK with persistent key | NOT RUN | Signing secrets not configured |
| APK ↔ commit correspondence on a real APK (aapt2) | NOT RUN | Needs signed release run |
| `verify-apk.sh` against real build-tools output | NOT RUN | Needs signed release run |
| Two consecutive builds: same signer, increasing versionCode | NOT RUN | Needs two signed runs |
| Release manifest accuracy on a real APK | NOT RUN | Needs signed release run |
| Physical device update without a computer | **PENDING** | No physical device available to this session |
| Data preservation across update | **PENDING** | Depends on device test |

### Cost

Actual additional expenses: $0. Public repository on standard runners only.

## Next milestone

M01 — Universal build core. Not started.
