# Contributing

Thanks for helping. G2D is early (milestone M00), so keep changes small and
tied to the current milestone in [PROGRESS.md](PROGRESS.md).

## Ground rules

- Read [AGENTS.md](AGENTS.md); its rules apply to humans too.
- One focused change per pull request, with the commands you ran and their
  results in the description. Say plainly what you did not verify.
- Pull requests run [`validate.yml`](.github/workflows/validate.yml) with a
  read-only token and no secrets. Signing and publishing never run on pull
  request code.
- New dependencies need a license check recorded in
  [docs/DEPENDENCIES.md](docs/DEPENDENCIES.md). GPL code cannot be copied into
  this repository.
- New third-party GitHub Actions must be pinned to a full commit SHA that you
  resolved yourself, with the version in a trailing comment.
- Never include keystores, passwords, tokens or private data.

## Local checks

See the command list in [AGENTS.md](AGENTS.md#checks-before-committing).

## License

By contributing you agree that your contributions are licensed under the MIT
License in [LICENSE](LICENSE).
