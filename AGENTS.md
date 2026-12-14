# Instructions for coding agents

These rules apply to any automated contributor (Claude Code, Codex, others)
and to humans.

## Scope

- Work only on the current milestone named in [PROGRESS.md](PROGRESS.md).
  Do not start the next milestone without an explicit request.
- Never add AI coding agents, AI chat, prompt-to-app generation, no-code
  tools, a mobile code editor, or mandatory paid services to the product.
  See [ROADMAP.md](ROADMAP.md#explicitly-out-of-scope).

## Truthfulness

- Never mark a test, build, signing check or device test as passed unless it
  was executed and its result observed. Record exact commands and exit codes.
- Physical-device acceptance cannot be replaced by emulator results.
- Never invent GitHub Action commit SHAs, checksums or versions. Resolve them
  from the source (for example `git ls-remote --tags https://github.com/<owner>/<repo>`).
- Do not describe full APK delivery as OTA patching. Do not claim universal
  OTA support or silent installation on every device.

## Security

- Never commit keystores, passwords, tokens, private repository data or
  private artifacts. Never print secrets in logs.
- Pull request workflows must not receive secrets or write permissions.
- Pin third-party GitHub Actions to full commit SHAs with a version comment.
- Do not bypass Android or Apple security mechanisms.

## Cost

- Zero additional cost. Do not enable billing, buy services, or require paid
  APIs. See [docs/COST_POLICY.md](docs/COST_POLICY.md).

## Dependencies and licenses

- Prefer existing open-source components; avoid speculative abstractions.
- Check licenses before adding a dependency and record it in
  [docs/DEPENDENCIES.md](docs/DEPENDENCIES.md). Do not copy GPL code into this
  MIT-licensed project.

## Git

- Do not push, publish releases, or enable automatic publishing unless the
  repository owner explicitly asks.

## Checks before committing

```sh
(cd examples/flutter-demo && dart format --output=none --set-exit-if-changed lib test && flutter analyze && flutter test)
python3 -m unittest discover scripts/ci/tests
actionlint            # if installed
shellcheck scripts/ci/*.sh   # if installed
```
