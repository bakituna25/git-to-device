/// Build metadata injected at compile time by CI.
///
/// CI passes `--dart-define=G2D_COMMIT_SHA=<sha>` using the exact revision
/// that was checked out for the build. Nothing here is hardcoded: a local
/// build without the define shows [unknownCommit].
library;

const String unknownCommit = 'unknown-local-build';

const String commitSha = String.fromEnvironment(
  'G2D_COMMIT_SHA',
  defaultValue: unknownCommit,
);

/// Returns the first [length] characters of a 40-character Git SHA, or the
/// value unchanged when it is not a full SHA.
String shortSha(String sha, {int length = 7}) {
  final isFullSha = RegExp(r'^[0-9a-f]{40}$').hasMatch(sha);
  return isFullSha ? sha.substring(0, length) : sha;
}
