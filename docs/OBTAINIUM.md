# Installing and updating the demo with Obtainium

[Obtainium](https://github.com/ImranR98/Obtainium) (GPL-3.0) is a free,
open-source Android app that installs and updates apps straight from their
release pages, including GitHub Releases. G2D M00 uses it unmodified as a
separate app; no Obtainium code is included in this repository.

Sources: Obtainium README and wiki ("How Apps are Tracked"); Android
`PackageInstaller.SessionParams` reference. Obtainium's UI labels change
between versions, so menu names below may differ slightly.

## Prerequisites

- A physical Android phone.
- At least one published demo release on this repository (see
  [DEVICE_TEST.md](DEVICE_TEST.md)). The repository must be public.
- Install Obtainium from its GitHub Releases page or F-Droid
  (`dev.imranr.obtainium.fdroid`), downloaded on the phone.

## Subscribe to the demo repository

1. Open Obtainium → **Add App**.
2. App source URL: `https://github.com/<owner>/<repo>`.
3. Leave pre-releases excluded (demo releases are normal releases).
4. If the release contains more than one APK in future, set an APK filter
   regular expression such as `g2d-demo-.*\.apk$` so exactly one APK matches.
   Background installs require exactly one candidate APK.
5. Tap **Add**. Obtainium reads the latest release (`v0.1.<versionCode>`).

## How new releases are detected

Obtainium checks sources periodically in the background (interval configurable
in its settings) and can be refreshed manually by pulling down on the app
list. It compares the release version with the installed version when both
use a standard format such as `x.y.z`. The demo uses `versionName =
0.1.<versionCode>` and tag `v0.1.<versionCode>` for that reason.

For public repositories Obtainium uses GitHub's API without credentials, which
is rate-limited per IP address; an optional GitHub token can be added in its
settings if checks start failing.

## Install the first APK

1. Tap the app in Obtainium → **Install**.
2. Android asks once to allow Obtainium to **install unknown apps**
   (Settings toggle for Obtainium). Allow it.
3. Confirm the Android install dialog. Google Play Protect may show a scan or
   warning for an app installed outside Play; this is expected for a test APK.
4. Open **G2D Demo**.

## Install an update

When Obtainium finds a newer release it shows an update notification. Tap
**Update**. Android installs the new APK over the old one. Because the
`applicationId` and signing certificate are unchanged, app data (the counter)
is kept. If the certificate differed, Android would refuse the update.

## Background (unattended) updates

Per Obtainium's wiki, an update can be installed in the background, without a
confirmation dialog, only when all of these hold:

- Android 12 or newer.
- The app targets a recent Android API level.
- Obtainium installed the currently installed version (it is the installer of
  record).
- Background updates are enabled globally and for the app.
- Exactly one APK matches.

These follow Android's `PackageInstaller.SessionParams.setRequireUserAction`
rules. Installs are best-effort and failures are not always reported.

## When the user must confirm

- The first install of the app.
- Granting "install unknown apps" to Obtainium (once).
- Any update on Android 11 or older.
- Updates where the conditions above are not met, for example the app was
  first installed by another installer (browser, `adb`, Play Store), or
  several APKs match.
- Some OEM builds may still prompt. G2D does not claim silent installation on
  every device.

## Battery management limitations

Background checks run as deferrable jobs. Doze, App Standby buckets and
vendor-specific battery savers can delay or skip them, so detection is not
instant. To reduce delays, set Obtainium's battery usage to **Unrestricted**
(Settings → Apps → Obtainium → Battery). For the M00 timing test, use a manual
refresh so timings are measurable and repeatable, and record which method was
used.
