#!/usr/bin/env python3
"""Writes a G2D release manifest (schemaVersion 1) for one Android APK.

All values are passed explicitly on the command line; the artifact size and
SHA-256 are computed from the file itself. Standard library only.
"""

import argparse
import hashlib
import json
import os
import re
import sys
from datetime import datetime, timezone

SCHEMA_VERSION = 1


def sha256_of(path: str) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--artifact", required=True)
    p.add_argument("--artifact-url", required=True)
    p.add_argument("--repository", required=True)
    p.add_argument("--branch", required=True)
    p.add_argument("--commit-sha", required=True)
    p.add_argument("--application-id", required=True)
    p.add_argument("--version-name", required=True)
    p.add_argument("--version-code", required=True, type=int)
    p.add_argument("--signing-cert-sha256", required=True)
    p.add_argument("--build-timestamp", help="ISO 8601 UTC; defaults to now")
    p.add_argument("--output", required=True)
    a = p.parse_args(argv)

    if not re.fullmatch(r"[0-9a-f]{40}", a.commit_sha):
        p.error("--commit-sha must be a full 40-character lowercase hex SHA")
    cert = a.signing_cert_sha256.replace(":", "").lower()
    if not re.fullmatch(r"[0-9a-f]{64}", cert):
        p.error("--signing-cert-sha256 must be 64 hex characters")
    if not 1 <= a.version_code <= 2100000000:
        p.error("--version-code must be between 1 and 2100000000")

    timestamp = a.build_timestamp or datetime.now(timezone.utc).strftime(
        "%Y-%m-%dT%H:%M:%SZ"
    )

    manifest = {
        "schemaVersion": SCHEMA_VERSION,
        "repository": a.repository,
        "branch": a.branch,
        "commitSha": a.commit_sha,
        "platform": "android",
        "framework": "flutter",
        "applicationId": a.application_id,
        "versionName": a.version_name,
        "versionCode": a.version_code,
        "buildTimestamp": timestamp,
        "artifactUrl": a.artifact_url,
        "artifactSize": os.path.getsize(a.artifact),
        "artifactSha256": sha256_of(a.artifact),
        "signingCertificateSha256": cert,
        # M00 delivers a complete, natively built APK. This is not an OTA patch.
        "updateType": "native-build",
    }
    with open(a.output, "w", encoding="utf-8") as out:
        json.dump(manifest, out, indent=2)
        out.write("\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
