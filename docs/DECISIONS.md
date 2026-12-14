# Decisions

Lightweight architecture decision records. Newest last.

## D001 — MIT license (recommended initial license)
MIT is short, permissive and compatible with the Flutter/Dart packages used
(BSD-3-Clause, Apache-2.0, MIT; see [DEPENDENCIES.md](DEPENDENCIES.md)). The
repository owner should confirm this choice before the first public release.

## D002 — Use Obtainium as an external updater; do not fork or embed it
Obtainium already polls GitHub Releases and installs APKs through Android's
installer. It is GPL-3.0, so its code must not be copied into this
MIT project. M00 uses it as a separate app only.

## D003 — Full APK delivery labelled `native-build`
M00 ships complete signed APKs. They are not OTA patches, and the manifest
says so with `updateType: native-build`.

## D004 — Separate untrusted validation from trusted signing and publishing
`validate.yml` (PRs, read-only, no secrets) and `android-release.yml`
(trusted branch, environments, signing, publishing) are separate workflows,
following GitHub's secure-use guidance. `pull_request_target` is not used.

## D005 — Install Flutter from the official archive instead of a third-party action
A short script downloads the pinned Flutter release from Google's bucket and
verifies the SHA-256 published in `releases_linux.json`. This avoids trusting
a third-party action. Only first-party `actions/*` actions are used, pinned to
full SHAs.

## D006 — Version code from workflow run number
`versionCode = offset + run_number`: monotonic, needs no state or extra
service, and stable across re-runs. Commit-count based codes were rejected
because they can go backwards after force-pushes or across branches.

## D007 — Manual trigger first; automatic publishing is opt-in
Publishing requires `publish: true` on a manual run. A push trigger exists but
is inert until the owner sets `G2D_AUTO_PUBLISH=true`, and the `g2d-release`
environment can require reviewer approval.

## D008 — Commit recorded in three places
Dart define (UI), APK manifest meta-data (machine-checkable with `aapt2`) and
the release manifest. CI fails if the APK manifest disagrees with the
checked-out SHA.

## D009 — Pinned toolchain
Flutter 3.50.3 stable (Dart 3.14.3), the current stable release on
2026-12-14 per `releases_linux.json`; Java 17 (Temurin) for the Gradle build,
matching the app's `JavaVersion.VERSION_17` target.

## D010 — Minimal app dependencies
`shared_preferences` for the persistent counter and `package_info_plus` to
read the versionName/versionCode Android actually installed (rather than
values the app was told at build time).
