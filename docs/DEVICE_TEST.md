# M00 physical device acceptance test

**Status: PENDING** — no physical device run has been recorded.
Emulator results do not count for this test.

## Preconditions

- Signing configured and verified ([SIGNING.md](SIGNING.md)).
- Repository is public; the Actions spending limit is $0.
- A physical Android phone with Obtainium installed ([OBTAINIUM.md](OBTAINIUM.md)).
- The phone is **not** connected to any computer for the whole test
  (no USB, no `adb`, no wireless debugging).
- The demo app is not already installed (or was installed by Obtainium).

## Procedure

| # | Step | How | Record |
| --- | --- | --- | --- |
| 1 | Publish signed build A from commit A | Actions → **Android release** → Run workflow on `main` with **publish** checked. | Run URL, commit A SHA, versionCode A, build job duration, APK size |
| 2 | Install build A on the phone | Obtainium → Add App (repo URL) → Install. | Number of taps/confirmations |
| 3 | Change and persist local data | Open G2D Demo, tap **Increment counter** N times (e.g. 3). Force-stop the app and reopen to confirm N persisted. | N, screenshot showing "Build A", short SHA, counter |
| 4 | Produce commit B with a visible change | Edit `examples/flutter-demo/lib/release_marker.dart` (e.g. label `'B'`, colour `Colors.teal`) and commit to `main`. Can be done from the GitHub web/mobile editor. | Commit B SHA |
| 5 | Trigger the cloud build | Run **Android release** again with **publish** checked (or let the push trigger run if `G2D_AUTO_PUBLISH=true`). | Trigger time T0 |
| 6 | Publish signed build B | Wait for the run to succeed. | Release published time T1, build duration, versionCode B (> A), cert SHA-256 identical to build A |
| 7 | Detect build B from the phone | Obtainium: pull to refresh (or wait for background check; state which). | Detected time T2 |
| 8 | Install build B without a computer | Tap Update; confirm if prompted. | Download finished T3, install finished T4, number of manual actions |
| 9 | Open the application | Launch G2D Demo. | — |
| 10 | Verify | Banner shows "Build B"; tap **Full** and compare the SHA with commit B; counter still equals N; build number equals versionCode B. | Pass/fail per item, screenshot |
| 11 | Timings | Build time = run duration; detection = T2 − T1; download = T3 − T2; install = T4 − T3; total = T4 − T0. | Table below |

## Results template

| Item | Value |
| --- | --- |
| Device model / Android version | |
| Obtainium version | |
| Build A run / commit / versionCode | |
| Build B run / commit / versionCode | |
| Signing certificate SHA-256 equal for A and B | |
| Build B duration | |
| Update detection time (manual or background) | |
| Download time | |
| Installation time | |
| Manual user actions (count and list) | |
| Visible change shown | |
| Commit SHA matches B | |
| Counter preserved | |
| Phone connected to a computer at any point | must be "no" |
| Result | PASSED / FAILED |
