# Git-to-Device (G2D)

**Push. Review. Run.**

Git-to-Device is an open-source developer infrastructure tool that removes the
personal computer from the mobile delivery loop.

| Today | With G2D |
| --- | --- |
| Git push → personal computer → pull → compile → connect phone → install → test | Git push → cloud build (or a compatible OTA patch) → device sync → open the updated app on a physical phone |

G2D works the same whether code was written by hand or by an external agent
such as Claude Code or Codex. It is **not** an AI app builder, a code editor,
or a no-code tool. See [ROADMAP.md](ROADMAP.md) for the full product vision
and [what is out of scope](ROADMAP.md#explicitly-out-of-scope).

## Status

Milestone **M00 — proof of concept** is in progress. See
[PROGRESS.md](PROGRESS.md) for verified results only.

M00 proves one thing: a Flutter app on a physical Android phone can be updated
from a GitHub commit without a personal computer, using GitHub Actions (free
for public repositories on standard runners) and the existing open-source
updater [Obtainium](https://github.com/ImranR98/Obtainium).

M00 delivers **complete, signed APKs** (`updateType: native-build`). It does
not do OTA code patching, and it does not claim silent installation on every
device.

## Repository layout

```
examples/flutter-demo/        Minimal Flutter demo app (version, build, commit, counter)
.github/workflows/validate.yml        Untrusted PR validation (no secrets)
.github/workflows/android-release.yml Trusted signed build + opt-in release
scripts/ci/                   Flutter install, APK verification, manifest writer
docs/                         Architecture, security, cost, decisions, guides
```

## Guides

- [Architecture](docs/ARCHITECTURE.md)
- [Signing setup (repository owner)](docs/SIGNING.md)
- [Release manifest](docs/RELEASE_MANIFEST.md)
- [Installing and updating with Obtainium](docs/OBTAINIUM.md)
- [Physical device acceptance test](docs/DEVICE_TEST.md)
- [Security](docs/SECURITY.md) · [Cost policy](docs/COST_POLICY.md) · [Decisions](docs/DECISIONS.md) · [Known issues](docs/KNOWN_ISSUES.md)

## Quick local check

```sh
cd examples/flutter-demo
flutter pub get --enforce-lockfile
flutter analyze
flutter test
python3 -m unittest discover scripts/ci/tests   # from the repository root
```

## License

MIT (recommended initial license; see [docs/DECISIONS.md](docs/DECISIONS.md)
and [docs/DEPENDENCIES.md](docs/DEPENDENCIES.md)).
