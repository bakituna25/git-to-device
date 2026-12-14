# Security

## Reporting

Until a private reporting channel exists, use GitHub's private vulnerability
reporting on this repository (if enabled by the owner). Do not open public
issues for vulnerabilities.

## Principles

- No credentials, signing keys, private repository data or private artifacts
  in the repository, logs or release assets.
- Do not bypass Android or Apple security mechanisms. Updates go through the
  platform installer and its signature checks.
- Least privilege for every workflow job.

## M00 threat model and mitigations

| Risk | Mitigation |
| --- | --- |
| Pull request code steals signing keys | PRs run only `validate.yml`: `contents: read`, no secrets, no environments. `pull_request_target` is not used. Signing runs only on the trusted branch in the `g2d-signing` environment. |
| Workflow edited on a feature branch to exfiltrate secrets | The `build` job's `if` requires the trusted branch, and the owner must restrict the `g2d-signing` and `g2d-release` environments to that branch (deployment branch policy). Environment secrets are not available to other branches. |
| Compromised third-party action | Only `actions/*` actions are used, each pinned to a full commit SHA resolved from the upstream repository. Flutter is downloaded from Google's release bucket and checked against its published SHA-256. |
| Secret printed in logs | Secrets are passed through environment variables only, never echoed; GitHub masks registered secrets. The keystore is written with `umask 077` to `$RUNNER_TEMP` and deleted in an `always()` step. |
| Release built with a throwaway key | Gradle refuses release builds in CI without `G2D_KEYSTORE_PATH`; `verify-apk.sh` requires exactly one signer whose certificate SHA-256 equals the owner-configured `G2D_EXPECTED_CERT_SHA256`. |
| Stale or superseded build becomes "latest" | Workflow concurrency cancels older runs on the same branch; the publish job refuses if the branch head moved or the versionCode is not higher than the latest release's. |
| Write token used by repository code | The publish job never checks out or runs repository code; it only downloads the verified artifact and calls `gh`. |
| Tampered download | Android rejects an update whose signing certificate differs from the installed app. The SHA-256 in the manifest only detects corruption: **a checksum published next to the file is not proof of authenticity**, because whoever can replace the file can replace the checksum. |
| Leaked test keystore | It is a test identity for a public demo only. Rotating it requires uninstalling the demo (Android cannot update across signing keys without key rotation lineage). Never reuse it for real apps. |

## Residual risks (accepted for M00)

- Anyone with write access to the trusted branch can change the workflow and
  use the signing secrets. Protect the branch and add environment reviewers.
- The release manifest is not itself signed. Signed manifests or build
  provenance attestations are candidates for M01/M11.
- Obtainium (GPL-3.0, third party) is trusted to download and hand APKs to
  Android's installer. G2D does not ship or modify it.
