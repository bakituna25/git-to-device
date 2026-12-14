# Roadmap

## Product vision

Git-to-Device removes the personal computer from the mobile application
delivery loop: **Git push → cloud build or compatible OTA patch → device
synchronization → open the updated application on a physical phone.**

It is professional developer infrastructure. It integrates with existing
development workflows (manual coding, Claude Code, Codex, any CI-friendly
tooling) and does not replace them.

### Long-term capabilities

- Existing GitHub repository integration and Git branch subscriptions.
- Automatic cloud builds and physical Android and iOS device delivery.
- Compatible OTA code updates where a framework supports them, with automatic
  native builds when OTA is unavailable.
- Installed commit tracking.
- Read-only source explorer: syntax highlighting, file search, Git diffs,
  commit history and pull request inspection.
- Build logs and opt-in runtime diagnostics.
- Safe rollback.
- Framework-specific adapters: Flutter, Kotlin + Jetpack Compose, Kotlin
  Multiplatform, Compose Multiplatform, Swift + SwiftUI, React Native + Expo,
  Java Android.
- Self-hosted infrastructure and a minimal mobile-first UI.

### Explicitly out of scope

G2D will never implement: an AI coding agent, AI chat, prompt-to-app
generation, no-code or low-code tools, autonomous source modification as a
product feature, a mobile code editor or IDE, mandatory cloud emulators,
unnecessary enterprise dashboards, or mandatory paid cloud services.

## Milestones

Each milestone is small and independently verifiable. Only M00 is being
implemented now.

| ID | Milestone | Status |
| --- | --- | --- |
| M00 | Git-to-Device proof of concept (Flutter → Android via GitHub Actions + Obtainium) | In progress, see [PROGRESS.md](PROGRESS.md) |
| M01 | Universal build core | Not started |
| M02 | Mobile client and device sync | Not started |
| M03 | Code explorer and review | Not started |
| M04 | Flutter OTA research | Not started |
| M05 | Self-hosted OTA engine | Not started |
| M06 | Android native and multiplatform | Not started |
| M07 | iOS support | Not started |
| M08 | Smart update router | Not started |
| M09 | Branch-to-phone and diagnostics | Not started |
| M10 | Private repositories and self-hosting | Not started |
| M11 | Security and reliability audit | Not started |
| M12 | Open-source launch | Not started |
