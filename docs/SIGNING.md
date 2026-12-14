# Signing setup (repository owner)

The demo APK must be signed with one **persistent test identity**. Android
only installs an update over an existing app when the signing certificate
matches, so a new key per build would force uninstalling (and losing data)
every time. CI therefore never signs releases with a temporary debug key.

> Signing is **not verified** until the steps below are done and a run of
> `Android release` passes its "Verify package, commit and signing
> certificate" step.

## 1. Generate the test keystore (once, on a machine you trust)

Requires a JDK (`keytool`). Run in a directory outside any Git repository.

```sh
keytool -genkeypair -v \
  -keystore g2d-demo-test.jks -storetype PKCS12 \
  -alias g2d-demo -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=G2D Demo Test Key"
```

`keytool` prompts for the password, so it does not land in shell history.
PKCS12 uses one password for the store and the key: use the same value for
`G2D_ANDROID_KEYSTORE_PASSWORD` and `G2D_ANDROID_KEY_PASSWORD`.

This is a **test identity for the public demo only**. Never use it for a real
application.

## 2. Record the certificate fingerprint (public, not secret)

```sh
keytool -list -v -keystore g2d-demo-test.jks -alias g2d-demo | grep 'SHA256:'
```

Copy the `SHA256:` value (colons are fine).

## 3. Create GitHub environments

Settings → Environments:

- `g2d-signing`: Deployment branches → "Selected branches" → only `main`
  (or your trusted branch).
- `g2d-release`: same branch rule; optionally add yourself as a required
  reviewer so every publication needs a click.

## 4. Add secrets to the `g2d-signing` environment

With the GitHub CLI (values are read from stdin or a prompt, never echoed):

```sh
base64 -w0 g2d-demo-test.jks | gh secret set G2D_ANDROID_KEYSTORE_BASE64 --env g2d-signing
gh secret set G2D_ANDROID_KEYSTORE_PASSWORD --env g2d-signing   # prompts
gh secret set G2D_ANDROID_KEY_PASSWORD      --env g2d-signing   # prompts (same value for PKCS12)
gh secret set G2D_ANDROID_KEY_ALIAS         --env g2d-signing   # enter: g2d-demo
```

On macOS use `base64 -i g2d-demo-test.jks` instead of `base64 -w0 ...`.
Or use the web UI: Settings → Environments → g2d-signing → Add secret.

| Secret (environment `g2d-signing`) | Value |
| --- | --- |
| `G2D_ANDROID_KEYSTORE_BASE64` | Base64 of the `.jks` file |
| `G2D_ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `G2D_ANDROID_KEY_ALIAS` | `g2d-demo` |
| `G2D_ANDROID_KEY_PASSWORD` | Key password (same as keystore for PKCS12) |

## 5. Add repository variables (Settings → Secrets and variables → Actions → Variables)

| Variable | Required | Value |
| --- | --- | --- |
| `G2D_EXPECTED_CERT_SHA256` | yes | Fingerprint from step 2 |
| `G2D_TRUSTED_BRANCH` | no | Defaults to `main` |
| `G2D_VERSION_CODE_OFFSET` | no | Defaults to `1000` |
| `G2D_AUTO_PUBLISH` | no | Leave **unset**. `true` enables build+publish on every push to the trusted branch. |

The fingerprint is public, so it is a variable, not a secret:

```sh
gh variable set G2D_EXPECTED_CERT_SHA256 --repo <owner>/<repo> --body '<SHA256 value from step 2>'
```

## 6. Store the keystore safely and delete local copies

Keep `g2d-demo-test.jks` and its password in a password manager or encrypted
backup. Delete any `.base64` copies. If the keystore is lost, future builds
cannot update installed copies; the demo must be uninstalled and reinstalled.

## 7. First verification run (no publishing)

Actions → **Android release** → **Run workflow** → branch `main`, leave
**publish** unchecked → **Run workflow**. Or:

```sh
gh workflow run android-release.yml --repo <owner>/<repo> --ref main -f publish=false
gh run watch --repo <owner>/<repo>
```

Signing counts as verified only when the step "Verify package, commit and
signing certificate" passes. Download the `g2d-demo-android` artifact to see
the APK and `g2d-release.json`. To publish later, run again with **publish**
checked (`-f publish=true`).

## Rotating or revoking

Replace the four secrets and `G2D_EXPECTED_CERT_SHA256` together. Devices with
the old build must uninstall it first (data is lost). APK Signature Scheme v3
key rotation is out of scope for M00.
