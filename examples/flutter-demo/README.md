# G2D Flutter demo

Minimal app for the M00 proof of concept. It shows:

- application version and Android build number (read from the installed package);
- the Git commit it was built from (`G2D_COMMIT_SHA`, injected by CI; tap **Full** for the 40-character SHA);
- a coloured "Build A" banner (`lib/release_marker.dart`) to change between builds;
- a counter stored with `shared_preferences` that must survive updates.

Local builds show `unknown-local-build` as the commit. See the repository
[README](../../README.md) for CI, signing and device testing.

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
```
