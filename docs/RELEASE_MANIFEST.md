# Release manifest (schema version 1)

Every verified build produces `g2d-release.json`, uploaded with the APK as a
workflow artifact and, when published, as a GitHub Release asset. Schema:
[schemas/release-manifest.v1.schema.json](schemas/release-manifest.v1.schema.json).
Writer: [`scripts/ci/make-release-manifest.py`](../scripts/ci/make-release-manifest.py).

| Field | Meaning |
| --- | --- |
| `schemaVersion` | `1`. Incremented on breaking changes. |
| `repository` | `owner/name` the build came from. |
| `branch` | Branch the run was triggered on. |
| `commitSha` | Full 40-character SHA that was checked out and built. |
| `platform` | `android` |
| `framework` | `flutter` |
| `applicationId` | Android package name (`dev.g2d.demo`), verified with `aapt2`. |
| `versionName` | `<major>.<minor>.<versionCode>`, verified with `aapt2`. |
| `versionCode` | Monotonic integer, verified with `aapt2`. |
| `buildTimestamp` | UTC time the manifest was written (`YYYY-MM-DDTHH:MM:SSZ`). |
| `artifactUrl` | Release download URL the APK will have if published. Before publication it does not resolve. |
| `artifactSize` | Bytes. |
| `artifactSha256` | SHA-256 of the APK. |
| `signingCertificateSha256` | Signer certificate digest reported by `apksigner`, required to equal `G2D_EXPECTED_CERT_SHA256`. |
| `updateType` | Always `native-build` in M00: a complete APK installed through Android's package installer. **Not an OTA code patch.** |

## Example

```json
{
  "schemaVersion": 1,
  "repository": "owner/g2d",
  "branch": "main",
  "commitSha": "0123456789abcdef0123456789abcdef01234567",
  "platform": "android",
  "framework": "flutter",
  "applicationId": "dev.g2d.demo",
  "versionName": "0.1.1042",
  "versionCode": 1042,
  "buildTimestamp": "2026-12-14T09:00:00Z",
  "artifactUrl": "https://github.com/owner/g2d/releases/download/v0.1.1042/g2d-demo-0.1.1042-0123456.apk",
  "artifactSize": 18000000,
  "artifactSha256": "<64 hex>",
  "signingCertificateSha256": "<64 hex>",
  "updateType": "native-build"
}
```

(Illustrative values only.)

## Checksums are not authenticity

`artifactSha256` detects corrupted or truncated downloads. It does **not**
prove who built the file: anyone able to replace the APK on the release could
also replace the manifest. Authenticity on Android comes from the APK
signature, which the OS checks against the installed app's certificate on
every update, and which users can compare with `signingCertificateSha256`.
Signed manifests or build provenance attestations are future work.
