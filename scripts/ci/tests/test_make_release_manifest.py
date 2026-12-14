"""Tests for make-release-manifest.py. Run: python3 -m unittest discover scripts/ci/tests"""

import hashlib
import json
import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "..", "make-release-manifest.py")
SCHEMA = os.path.join(HERE, "..", "..", "..", "docs", "schemas", "release-manifest.v1.schema.json")
SHA = "0123456789abcdef0123456789abcdef01234567"
CERT = "AB:" * 31 + "AB"


class ManifestTest(unittest.TestCase):
    def run_script(self, tmp, **overrides):
        apk = os.path.join(tmp, "app.apk")
        with open(apk, "wb") as handle:
            handle.write(b"not really an apk")
        out = os.path.join(tmp, "m.json")
        args = {
            "--artifact": apk,
            "--artifact-url": "https://github.com/o/r/releases/download/v0.1.1042/app.apk",
            "--repository": "o/r",
            "--branch": "main",
            "--commit-sha": SHA,
            "--application-id": "dev.g2d.demo",
            "--version-name": "0.1.1042",
            "--version-code": "1042",
            "--signing-cert-sha256": CERT,
            "--build-timestamp": "2026-12-14T09:00:00Z",
            "--output": out,
        }
        args.update(overrides)
        argv = [sys.executable, SCRIPT]
        for key, value in args.items():
            argv += [key, value]
        result = subprocess.run(argv, capture_output=True, text=True)
        return result, out, apk

    def test_writes_expected_fields(self):
        with tempfile.TemporaryDirectory() as tmp:
            result, out, apk = self.run_script(tmp)
            self.assertEqual(result.returncode, 0, result.stderr)
            with open(out, encoding="utf-8") as handle:
                manifest = json.load(handle)
            with open(apk, "rb") as handle:
                data = handle.read()
            self.assertEqual(manifest["schemaVersion"], 1)
            self.assertEqual(manifest["updateType"], "native-build")
            self.assertEqual(manifest["platform"], "android")
            self.assertEqual(manifest["framework"], "flutter")
            self.assertEqual(manifest["commitSha"], SHA)
            self.assertEqual(manifest["versionCode"], 1042)
            self.assertEqual(manifest["artifactSize"], len(data))
            self.assertEqual(manifest["artifactSha256"], hashlib.sha256(data).hexdigest())
            self.assertEqual(manifest["signingCertificateSha256"], "ab" * 32)

    def test_matches_schema_when_jsonschema_available(self):
        try:
            import jsonschema
        except ImportError:
            self.skipTest("jsonschema not installed")
        with tempfile.TemporaryDirectory() as tmp:
            result, out, _ = self.run_script(tmp)
            self.assertEqual(result.returncode, 0, result.stderr)
            with open(out, encoding="utf-8") as handle, open(SCHEMA, encoding="utf-8") as schema:
                jsonschema.validate(json.load(handle), json.load(schema))

    def test_rejects_short_sha(self):
        with tempfile.TemporaryDirectory() as tmp:
            result, _, _ = self.run_script(tmp, **{"--commit-sha": SHA[:7]})
            self.assertNotEqual(result.returncode, 0)

    def test_rejects_bad_version_code(self):
        with tempfile.TemporaryDirectory() as tmp:
            result, _, _ = self.run_script(tmp, **{"--version-code": "0"})
            self.assertNotEqual(result.returncode, 0)


if __name__ == "__main__":
    unittest.main()
