"""Unit tests for scripts/update-deskdive-formula.py."""

from __future__ import annotations

import importlib.util
import io
import shutil
import subprocess
import sys
import tarfile
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location(
    "update_deskdive_formula",
    ROOT / "scripts" / "update-deskdive-formula.py",
)
assert SPEC is not None and SPEC.loader is not None
deskdive_updater = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(deskdive_updater)

sys.path.insert(0, str(ROOT / "scripts"))
import bump  # noqa: E402


def make_tarball(path: Path, members: list[tuple[str, bytes, int, int]]) -> None:
    with tarfile.open(path, "w:gz") as archive:
        for name, data, mode, kind in members:
            info = tarfile.TarInfo(name=name)
            info.type = kind
            info.mode = mode
            if kind == tarfile.REGTYPE:
                info.size = len(data)
                archive.addfile(info, io.BytesIO(data))
            else:
                archive.addfile(info)


class UpdateDeskdiveFormulaTests(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = Path(tempfile.mkdtemp(prefix="deskdive-test-"))
        self.addCleanup(shutil.rmtree, self.tmp)

    def test_parse_sha256sums_valid(self) -> None:
        arm_sha = "a" * 64
        linux_sha = "B" * 64
        parsed = deskdive_updater.parse_sha256sums(
            f"{arm_sha}  deskdive-aarch64-apple-darwin.tar.gz\n"
            f"{linux_sha} *deskdive-x86_64-unknown-linux-gnu.tar.gz\n\n"
        )
        self.assertEqual(
            parsed,
            {
                "deskdive-aarch64-apple-darwin.tar.gz": arm_sha,
                "deskdive-x86_64-unknown-linux-gnu.tar.gz": linux_sha.lower(),
            },
        )

    def test_parse_sha256sums_rejects_malformed_or_conflicting(self) -> None:
        with self.assertRaises(ValueError):
            deskdive_updater.parse_sha256sums("not-a-sha  deskdive.tar.gz\n")
        with self.assertRaises(ValueError):
            deskdive_updater.parse_sha256sums(
                f"{'a' * 64}  deskdive.tar.gz\n{'b' * 64}  deskdive.tar.gz\n"
            )

    def test_validate_archive_accepts_valid_macos_and_linux(self) -> None:
        macos_tar = self.tmp / "macos.tar.gz"
        make_tarball(
            macos_tar,
            [
                ("LICENSE-MIT", b"MIT", 0o644, tarfile.REGTYPE),
                ("THIRD_PARTY_LICENSES", b"", 0o755, tarfile.DIRTYPE),
                ("deskdive", b"\xcf\xfa\xed\xfe" + b"\x00" * 16, 0o755, tarfile.REGTYPE),
            ],
        )
        deskdive_updater.validate_archive(macos_tar, deskdive_updater.MACHO_MAGICS)

        linux_tar = self.tmp / "linux.tar.gz"
        make_tarball(
            linux_tar,
            [("./deskdive", b"\x7fELF" + b"\x00" * 16, 0o755, tarfile.REGTYPE)],
        )
        deskdive_updater.validate_archive(linux_tar, deskdive_updater.ELF_MAGICS)

    def test_validate_archive_rejects_unsafe_or_wrong_binary(self) -> None:
        traversal_tar = self.tmp / "traversal.tar.gz"
        make_tarball(
            traversal_tar,
            [("../deskdive", b"\x7fELF" + b"\x00" * 16, 0o755, tarfile.REGTYPE)],
        )
        with self.assertRaises(ValueError):
            deskdive_updater.validate_archive(traversal_tar, deskdive_updater.ELF_MAGICS)

        symlink_tar = self.tmp / "symlink.tar.gz"
        with tarfile.open(symlink_tar, "w:gz") as archive:
            info = tarfile.TarInfo(name="deskdive")
            info.type = tarfile.SYMTYPE
            info.linkname = "/bin/sh"
            archive.addfile(info)
        with self.assertRaises(ValueError):
            deskdive_updater.validate_archive(symlink_tar, deskdive_updater.ELF_MAGICS)

        wrong_magic_tar = self.tmp / "wrong_magic.tar.gz"
        make_tarball(
            wrong_magic_tar,
            [("deskdive", b"#!/bin/sh\n", 0o755, tarfile.REGTYPE)],
        )
        with self.assertRaises(ValueError):
            deskdive_updater.validate_archive(wrong_magic_tar, deskdive_updater.MACHO_MAGICS)

        non_exec_tar = self.tmp / "non_exec.tar.gz"
        make_tarball(
            non_exec_tar,
            [("deskdive", b"\x7fELF" + b"\x00" * 16, 0o644, tarfile.REGTYPE)],
        )
        with self.assertRaises(ValueError):
            deskdive_updater.validate_archive(non_exec_tar, deskdive_updater.ELF_MAGICS)

    def test_rendered_formula_is_valid_ruby_and_bump_compatible(self) -> None:
        checksums = {
            "deskdive-aarch64-apple-darwin.tar.gz": "1" * 64,
            "deskdive-x86_64-apple-darwin.tar.gz": "2" * 64,
            "deskdive-aarch64-unknown-linux-gnu.tar.gz": "3" * 64,
            "deskdive-x86_64-unknown-linux-gnu.tar.gz": "4" * 64,
        }
        formula_dir = self.tmp / "Formula"
        formula_dir.mkdir()
        formula_path = formula_dir / "deskdive.rb"
        formula_path.write_text(
            deskdive_updater.render_formula("0.5.1", checksums),
            encoding="utf-8",
        )
        subprocess.run(["ruby", "-c", str(formula_path)], check=True, stdout=subprocess.DEVNULL)

        # Ensure scripts/bump.py can also parse and bump the generated formula cleanly.
        new_checksums = {name: chr(ord(sha[0]) + 4) * 64 for name, sha in checksums.items()}
        release_path = self.tmp / "release.json"
        release_path.write_text(
            '{"tag_name": "v0.6.0", "assets": ['
            + ",".join(
                f'{{"name": "{name}", "state": "uploaded", '
                f'"browser_download_url": "https://github.com/lymvista/DeskDive/releases/download/v0.6.0/{name}", '
                f'"digest": "sha256:{sha}"}}'
                for name, sha in new_checksums.items()
            )
            + "]}",
            encoding="utf-8",
        )
        changed, version, name = bump.bump_file(
            repo_root=self.tmp,
            relative_file="Formula/deskdive.rb",
            raw_version="v0.6.0",
            source_repo="lymvista/DeskDive",
            release_json=str(release_path),
        )
        self.assertTrue(changed)
        self.assertEqual(version, "0.6.0")
        self.assertEqual(name, "deskdive")
        subprocess.run(["ruby", "-c", str(formula_path)], check=True, stdout=subprocess.DEVNULL)


if __name__ == "__main__":
    unittest.main()
