# Architecture

## Target architecture (long term, not implemented)

```
GitHub repo ──push──▶ Build core (M01) ──▶ Update router (M08) ─┬─▶ OTA patch (M04/M05, where compatible)
   │                    framework adapters                        └─▶ Native build (APK / IPA)
   │                                                                       │
   └──read-only──▶ Mobile client (M02/M03): branch subscriptions,          ▼
                   installed-commit tracking, code explorer, logs ◀── Device sync
```

Framework adapters (Flutter, Compose, KMP/CMP, SwiftUI, React Native/Expo,
Java Android) plug into the build core. The update router chooses an OTA patch
only when a framework and change are proven compatible; otherwise it falls
back to a native build. Self-hosting (M10) must be possible for every
component. None of this exists yet.

## M00 architecture (implemented)

M00 uses only existing, free components:

```
commit on trusted branch
   │  (manual dispatch, or push if G2D_AUTO_PUBLISH=true)
   ▼
GitHub Actions: android-release.yml
   build job  (contents: read, environment g2d-signing)
     checkout exact SHA → pinned Flutter (sha256 verified) → analyze → test
     → versionCode = offset + run_number → signed release APK
     → verify-apk.sh: applicationId, versionCode/Name, manifest commit,
       single signer, certificate == G2D_EXPECTED_CERT_SHA256
     → SHA-256 + g2d-release.json → workflow artifact
   publish job (contents: write, environment g2d-release, only if requested)
     no checkout → refuse if branch head moved or versionCode not newest
     → GitHub Release (APK, .sha256, g2d-release.json), marked latest
   ▼
Obtainium on the phone polls GitHub Releases → downloads APK
   ▼
Android PackageInstaller installs the update (user confirmation unless
Android's background-update conditions are met), keeping app data because
the signing certificate and applicationId match.
```

Untrusted pull request code runs only in `validate.yml`: read-only token,
no secrets, no publishing.

### Commit identity

The build job checks out `github.sha`, confirms `git rev-parse HEAD`, and
passes the same value into:

1. the Dart code (`--dart-define=G2D_COMMIT_SHA`), shown in the app;
2. the APK manifest (`<meta-data android:name="dev.g2d.COMMIT_SHA">`), checked
   by `verify-apk.sh` with `aapt2`;
3. the release manifest (`commitSha`) and the release's `--target`.

### Version codes

`versionCode = G2D_VERSION_CODE_OFFSET (default 1000) + github.run_number`.
`run_number` increases for every run of the workflow and is unchanged by
re-runs (same commit, same code). `versionName = <major>.<minor>.<versionCode>`
from `pubspec.yaml`, so Obtainium can compare versions in a standard `x.y.z`
format. See [KNOWN_ISSUES.md](KNOWN_ISSUES.md) for the reset caveat.
