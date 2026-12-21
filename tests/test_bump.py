"""Unit tests for scripts/bump.py."""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import bump  # noqa: E402


class BumpTests(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = Path(tempfile.mkdtemp(prefix="bump-test-"))
        self.addCleanup(shutil.rmtree, self.tmp)
        (self.tmp / "Casks").mkdir()
        (self.tmp / "Formula").mkdir()

    def _copy_real(self, rel: str) -> Path:
        dst = self.tmp / rel
        shutil.copy2(ROOT / rel, dst)
        return dst

    def _write_json(self, name: str, payload: dict) -> str:
        path = self.tmp / name
        path.write_text(json.dumps(payload), encoding="utf-8")
        return str(path)

    def test_single_cask_explicit_sha256(self) -> None:
        dst = self._copy_real("Casks/upsclr.rb")
        new_sha = "a" * 64
        changed, version, name = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Casks/upsclr.rb",
            raw_version="v1.2.0",
            sha256=new_sha,
        )
        self.assertTrue(changed)
        self.assertEqual(version, "1.2.0")
        self.assertEqual(name, "upsclr")
        text = dst.read_text(encoding="utf-8")
        self.assertIn('  version "1.2.0"\n', text)
        self.assertIn(f'  sha256 "{new_sha}"\n', text)
        self.assertIn(
            'url "https://github.com/gridness/upsclr/releases/download/v#{version}/Upsclr_#{version}_arm64.dmg"',
            text,
        )
        self.assertIn(
            'url "https://github.com/gridness/upsclr/releases/latest/download/appcast.xml"',
            text,
        )

    def test_single_cask_resolves_sha256_from_release_api(self) -> None:
        dst = self._copy_real("Casks/touchy.rb")
        new_sha = "b" * 64
        release_path = self._write_json(
            "release.json",
            {
                "tag_name": "v1.2.0",
                "assets": [
                    {
                        "name": "Touchy_1.2.0_arm64.dmg",
                        "state": "uploaded",
                        "browser_download_url": "https://github.com/gridness/touchy/releases/download/v1.2.0/Touchy_1.2.0_arm64.dmg",
                        "digest": f"sha256:{new_sha}",
                    },
                    {
                        "name": "appcast.xml",
                        "state": "uploaded",
                        "browser_download_url": "https://github.com/gridness/touchy/releases/download/v1.2.0/appcast.xml",
                        "digest": "sha256:" + ("9" * 64),
                    },
                ],
            },
        )
        changed, version, name = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Casks/touchy.rb",
            raw_version="1.2.0",
            source_repo="gridness/touchy",
            release_json=release_path,
        )
        self.assertTrue(changed)
        self.assertEqual(version, "1.2.0")
        self.assertEqual(name, "touchy")
        text = dst.read_text(encoding="utf-8")
        self.assertIn('  version "1.2.0"\n', text)
        self.assertIn(f'  sha256 "{new_sha}"\n', text)

    def test_multi_arch_formula_cargo_cleaner(self) -> None:
        dst = self._copy_real("Formula/cargo-cleaner.rb")
        targets = {
            "aarch64-apple-darwin": "1" * 64,
            "x86_64-apple-darwin": "2" * 64,
            "aarch64-unknown-linux-gnu": "3" * 64,
            "x86_64-unknown-linux-gnu": "4" * 64,
        }
        release_path = self._write_json(
            "release.json",
            {
                "tag_name": "v0.4.0",
                "assets": [
                    {
                        "name": f"cargo-cleaner-v0.4.0-{target}.tar.gz",
                        "state": "uploaded",
                        "browser_download_url": f"https://github.com/gridness/cargo-cleaner/releases/download/v0.4.0/cargo-cleaner-v0.4.0-{target}.tar.gz",
                        "digest": f"sha256:{sha}",
                    }
                    for target, sha in targets.items()
                ],
            },
        )
        latest_path = self._write_json("latest.json", {"tag_name": "v0.4.0"})

        changed, version, name = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Formula/cargo-cleaner.rb",
            raw_version="v0.4.0",
            source_repo="gridness/cargo-cleaner",
            require_latest=True,
            release_json=release_path,
            latest_json=latest_path,
        )
        self.assertTrue(changed)
        self.assertEqual(version, "0.4.0")
        self.assertEqual(name, "cargo-cleaner")

        text = dst.read_text(encoding="utf-8")
        self.assertIn('  version "0.4.0"\n', text)
        self.assertNotIn("0.3.0", text)
        for target, sha in targets.items():
            self.assertIn(f"cargo-cleaner-v0.4.0-{target}.tar.gz", text)
            self.assertIn(f'sha256 "{sha}"', text)

        subprocess.run(["ruby", "-c", str(dst)], check=True, stdout=subprocess.DEVNULL)

    def test_require_latest_skips_stale_release(self) -> None:
        dst = self._copy_real("Formula/cargo-cleaner.rb")
        before = dst.read_text(encoding="utf-8")
        latest_path = self._write_json("latest.json", {"tag_name": "v0.5.0"})
        changed, _, _ = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Formula/cargo-cleaner.rb",
            raw_version="0.4.0",
            source_repo="gridness/cargo-cleaner",
            require_latest=True,
            latest_json=latest_path,
        )
        self.assertFalse(changed)
        self.assertEqual(dst.read_text(encoding="utf-8"), before)

    def test_skips_downgrade(self) -> None:
        dst = self._copy_real("Casks/allpaper.rb")
        before = dst.read_text(encoding="utf-8")
        changed, _, _ = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Casks/allpaper.rb",
            raw_version="1.4.0",
            sha256="c" * 64,
        )
        self.assertFalse(changed)
        self.assertEqual(dst.read_text(encoding="utf-8"), before)

    def test_skips_prerelease_version(self) -> None:
        dst = self._copy_real("Casks/allpaper.rb")
        before = dst.read_text(encoding="utf-8")
        changed, _, _ = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Casks/allpaper.rb",
            raw_version="2.0.0-beta.1",
            sha256="c" * 64,
        )
        self.assertFalse(changed)
        self.assertEqual(dst.read_text(encoding="utf-8"), before)

    def test_idempotent_same_version_same_sha(self) -> None:
        dst = self._copy_real("Casks/upsclr.rb")
        before = dst.read_text(encoding="utf-8")
        changed, _, _ = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Casks/upsclr.rb",
            raw_version="1.1.0",
            sha256="0f11f8ed34e0b469d1d33d4388c5162c58d9e067cad054730ffe2f8fc7983a87",
        )
        self.assertFalse(changed)
        self.assertEqual(dst.read_text(encoding="utf-8"), before)

    def test_rejects_path_traversal(self) -> None:
        with self.assertRaises(ValueError):
            bump.bump_file(
                repo_root=self.tmp,
                relative_file="../README.md",
                raw_version="1.0.0",
                sha256="a" * 64,
            )

    def test_rejects_single_sha_for_multi_arch(self) -> None:
        self._copy_real("Formula/cargo-cleaner.rb")
        with self.assertRaises(ValueError):
            bump.bump_file(
                repo_root=self.tmp,
                relative_file="Formula/cargo-cleaner.rb",
                raw_version="0.4.0",
                sha256="a" * 64,
            )

    def test_formula_without_version_stanza(self) -> None:
        dst = self._copy_real("Formula/nospeaker.rb")
        new_sha = "d" * 64
        changed, version, name = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Formula/nospeaker.rb",
            raw_version="9.9.9",
            sha256=new_sha,
        )
        self.assertTrue(changed)
        self.assertEqual(version, "9.9.9")
        self.assertEqual(name, "nospeaker")
        text = dst.read_text(encoding="utf-8")
        self.assertIn("/releases/download/v9.9.9/nospeaker.zip", text)
        self.assertIn(f'sha256 "{new_sha}"', text)
        subprocess.run(["ruby", "-c", str(dst)], check=True, stdout=subprocess.DEVNULL)

    def test_cli_writes_github_output(self) -> None:
        self._copy_real("Casks/touchy.rb")
        gh_out = self.tmp / "github_output.txt"
        rc = bump.main([
            "--tap-root", str(self.tmp),
            "--file", "Casks/touchy.rb",
            "--version", "1.2.3",
            "--sha256", "e" * 64,
            "--github-output", str(gh_out),
        ])
        self.assertEqual(rc, 0)
        outputs = dict(line.split("=", 1) for line in gh_out.read_text(encoding="utf-8").splitlines())
        self.assertEqual(outputs, {"changed": "true", "version": "1.2.3", "name": "touchy"})


if __name__ == "__main__":
    unittest.main()
