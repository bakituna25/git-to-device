# Known issues and limitations (M00)

1. **Android APK build not executed yet.** The development container could
   not reach `dl.google.com`, so no Android SDK was available and
   `flutter build apk` was never run there. The Gradle signing and manifest
   changes are verified only by the first CI run.
2. **Signed release workflow not executed yet.** It needs the signing
   secrets from [SIGNING.md](SIGNING.md). See [PROGRESS.md](../PROGRESS.md)
   for the current CI state.
3. **`verify-apk.sh` tested only against stub `aapt2`/`apksigner` output.**
   Real tool output formats are confirmed only in CI.
4. **Dart snapshot commit check is a warning, not a failure.** The AOT
   snapshot format is not a stable contract; the APK manifest check is
   authoritative.
5. **versionCode resets if the workflow is renamed or recreated**, because
   `run_number` restarts. Raise `G2D_VERSION_CODE_OFFSET` above the last
   published versionCode before running again. The publish job also refuses a
   versionCode that is not higher than the latest release's.
6. **Background updates are not guaranteed.** They depend on Android 12+,
   installer-of-record, target SDK and OEM battery policies
   ([OBTAINIUM.md](OBTAINIUM.md)).
7. **Release manifest is unsigned.** Checksums are not proof of authenticity.
8. **Physical device acceptance test is PENDING.**
9. **Debug APK in PR validation** is a compile check only and is never
   uploaded or published.
