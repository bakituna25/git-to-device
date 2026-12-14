# Dependencies and licenses

Checked on 2026-12-14 by reading the `LICENSE` file of every package locked
in `examples/flutter-demo/pubspec.lock` in the local pub cache.

| Kind | Packages | License |
| --- | --- | --- |
| Direct | `shared_preferences` 2.5.6, `package_info_plus` 10.2.2, `material_ui` 1.13.0 | BSD-3-Clause |
| Dev | `flutter_lints` 6.0.0, `shared_preferences_platform_interface` 2.4.2 | BSD-3-Clause |
| Transitive | all others except below | BSD-3-Clause |
| Transitive | `clock`, `fake_async`, `material_color_utilities` | Apache-2.0 |
| Transitive | `yaml` | MIT |
| SDK | Flutter, Dart | BSD-3-Clause |

No GPL or other copyleft packages are included in the app. BSD-3-Clause and
Apache-2.0 require keeping copyright notices in distributions; Flutter's
built-in license registry bundles them in the APK (viewable with
`showLicensePage`).

## Tools used but not distributed

| Tool | License | Use |
| --- | --- | --- |
| Obtainium | GPL-3.0 | Separate app on the phone. Not forked, linked or copied. |
| `actions/checkout`, `actions/setup-java`, `actions/upload-artifact`, `actions/download-artifact` | MIT | CI only |
| Android SDK build tools (`aapt2`, `apksigner`) | Apache-2.0 | CI only, preinstalled on the runner |

## Pinned GitHub Actions

Resolved with `git ls-remote --tags https://github.com/actions/<name>.git`
on 2026-12-14 (lightweight tags, so the SHA is the commit):

| Action | Version | Commit |
| --- | --- | --- |
| actions/checkout | v7.0.1 | `3d3c42e5aac5ba805825da76410c181273ba90b1` |
| actions/setup-java | v6.3.0 | `d1374f8ac74474200d16ef8ecee22c7ae7a51880` |
| actions/upload-artifact | v7.0.2 | `cf430e030ddbb5b0abf93d22962f4752f3646cd9` |
| actions/download-artifact | v8.0.2 | `9000827ccba6bdab643e8b6fd33ac0654aef8333` |
