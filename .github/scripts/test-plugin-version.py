"""Exercise the version policy without GitHub or either plugin host."""

import runpy
import unittest
from pathlib import Path


check = runpy.run_path(str(Path(__file__).with_name("check-plugin-version.py")))["check"]


class PluginVersionTest(unittest.TestCase):
    def test_initial_version_and_numeric_increase(self):
        for previous, version in [(None, "0.1.0"), ("0.1.9", "0.1.10"), ("0.9.0", "1.0.0")]:
            with self.subTest(previous=previous, version=version):
                manifest = {"version": version}
                self.assertEqual(check(previous, manifest, manifest), version)

    def test_rejects_unchanged_lower_and_malformed_versions(self):
        for version in ("0.1.9", "0.1.8", "0.01.10", "0.2.0-alpha"):
            with self.subTest(version=version), self.assertRaises(ValueError):
                manifest = {"version": version}
                check("0.1.9", manifest, manifest)

    def test_rejects_divergent_manifest_metadata(self):
        for field in ("name", "version", "description", "author", "homepage", "license"):
            with self.subTest(field=field), self.assertRaisesRegex(ValueError, f"same {field}"):
                claude = {"version": "0.1.0", field: "0.1.0"}
                codex = {**claude, field: "different"}
                check(None, claude, codex)

    def test_rejects_missing_version_and_invalid_base_version(self):
        with self.assertRaisesRegex(ValueError, "Expected MAJOR.MINOR.PATCH"):
            check(None, {}, {})
        manifest = {"version": "0.1.0"}
        with self.assertRaisesRegex(ValueError, "Expected MAJOR.MINOR.PATCH"):
            check("master", manifest, manifest)

    def test_allows_host_specific_fields(self):
        claude = {"version": "0.1.1", "icon": "./assets/icon.png"}
        codex = {"version": "0.1.1", "interface": {"logo": "./assets/icon.png"}}
        self.assertEqual(check("0.1.0", claude, codex), "0.1.1")


if __name__ == "__main__":
    unittest.main()
