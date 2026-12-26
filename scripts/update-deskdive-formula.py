import hashlib
import json
import re
import subprocess
import tarfile
from pathlib import Path, PurePosixPath
from tempfile import TemporaryDirectory


REPOSITORY = "lymvista/DeskDive"
RELEASE_URL = f"https://github.com/{REPOSITORY}/releases/download"
FORMULA = Path(__file__).resolve().parents[1] / "Formula" / "deskdive.rb"
VERSION = r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}"
TAG = re.compile(rf"v{VERSION}")
SHA256 = re.compile(r"[0-9a-f]{64}")
SHA256SUMS_ASSET = "SHA256SUMS"
MAX_CHECKSUMS_SIZE = 64 * 1024
MAX_ARCHIVE_SIZE = 64 * 1024 * 1024
MAX_UNCOMPRESSED_SIZE = 128 * 1024 * 1024
MAX_BINARY_SIZE = 64 * 1024 * 1024

MACHO_MAGICS = (b"\xcf\xfa\xed\xfe", b"\xca\xfe\xba\xbe", b"\xca\xfe\xba\xbf")
ELF_MAGICS = (b"\x7fELF",)

TARGETS = {
    "macos": {
        "arm": ("deskdive-aarch64-apple-darwin.tar.gz", MACHO_MAGICS),
        "intel": ("deskdive-x86_64-apple-darwin.tar.gz", MACHO_MAGICS),
    },
    "linux": {
        "arm": ("deskdive-aarch64-unknown-linux-gnu.tar.gz", ELF_MAGICS),
        "intel": ("deskdive-x86_64-unknown-linux-gnu.tar.gz", ELF_MAGICS),
    },
}


def version_key(version):
    return tuple(map(int, version.split(".")))


def latest_release():
    pages = json.loads(subprocess.check_output([
        "gh", "api", "--paginate", "--slurp", f"repos/{REPOSITORY}/releases?per_page=100",
    ]))
    # ASVS 1.2.2, 2.2.1: Only stable semver tags can become URL path components.
    releases = [
        release for page in pages for release in page
        if not release["draft"] and not release["prerelease"] and TAG.fullmatch(release["tag_name"])
    ]
    if not releases:
        raise ValueError("GitHub returned no stable DeskDive releases")
    return max(releases, key=lambda release: version_key(release["tag_name"].removeprefix("v")))


def download_asset(asset, tag, directory, max_size):
    name = asset["name"]
    url = f"{RELEASE_URL}/{tag}/{name}"
    digest = re.fullmatch(r"sha256:([0-9a-f]{64})", asset.get("digest") or "")
    size = asset["size"]
    if asset["state"] != "uploaded" or asset["browser_download_url"] != url or not digest or not 0 < size <= max_size:
        raise ValueError(f"Expected a published {name} asset with a valid SHA-256 digest for {tag}")

    path = directory / name
    # ASVS 12.1.1, 12.3.1: Require HTTPS for both GitHub and its download redirects.
    subprocess.run([
        "curl", "--fail", "--silent", "--show-error", "--location",
        "--proto", "=https", "--proto-redir", "=https", "--tlsv1.2",
        "--connect-timeout", "15", "--max-time", "120", "--retry", "3",
        "--max-filesize", str(size), "--output", str(path), url,
    ], check=True)
    # ASVS 11.4.1: Verify the downloaded artifact before pinning its digest.
    with path.open("rb") as fh:
        checksum = hashlib.file_digest(fh, "sha256").hexdigest()
    if path.stat().st_size != size or checksum != digest[1]:
        raise ValueError(f"Downloaded {name} does not match GitHub's release metadata")
    return path, checksum


def parse_sha256sums(text):
    checksums = {}
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        match = re.fullmatch(r"([0-9a-fA-F]{64})\s+\*?([^\s/]+)", line)
        if match is None:
            raise ValueError(f"Unexpected line in {SHA256SUMS_ASSET}: {raw_line!r}")
        digest = match[1].lower()
        filename = match[2]
        if filename in checksums and checksums[filename] != digest:
            raise ValueError(f"Conflicting {SHA256SUMS_ASSET} entries for {filename}")
        checksums[filename] = digest
    return checksums


def validate_archive(path, expected_magics):
    # ASVS 5.2.2, 5.2.3, 5.2.5: Inspect the tarball without extracting it to disk.
    total_size = 0
    found_binary = False
    with tarfile.open(path, "r:gz") as archive:
        for member in archive.getmembers():
            if "\\" in member.name or member.name.startswith("/"):
                raise ValueError(f"Unsafe archive member path in {path.name}: {member.name!r}")
            parts = PurePosixPath(member.name).parts
            if not parts or ".." in parts:
                raise ValueError(f"Unsafe archive member path in {path.name}: {member.name!r}")
            if not (member.isreg() or member.isdir()):
                raise ValueError(f"Unsupported archive member type in {path.name}: {member.name!r}")
            if member.size < 0:
                raise ValueError(f"Invalid member size in {path.name}: {member.name!r}")
            total_size += member.size
            if total_size > MAX_UNCOMPRESSED_SIZE:
                raise ValueError(f"Uncompressed archive exceeds size limit: {path.name}")

            if parts == ("deskdive",):
                if found_binary:
                    raise ValueError(f"Duplicate deskdive executable in {path.name}")
                if not member.isreg() or not member.mode & 0o111 or not 0 < member.size <= MAX_BINARY_SIZE:
                    raise ValueError(f"Expected a regular deskdive executable in {path.name}")
                extracted = archive.extractfile(member)
                if extracted is None:
                    raise ValueError(f"Could not read deskdive executable in {path.name}")
                with extracted:
                    magic = extracted.read(4)
                if magic not in expected_magics:
                    raise ValueError(f"Unexpected deskdive executable header in {path.name}: {magic!r}")
                found_binary = True

    if not found_binary:
        raise ValueError(f"Missing deskdive executable in {path.name}")


def verify_archive_asset(asset, tag, directory, expected_sha256sums, expected_magics):
    name = asset["name"]
    expected = expected_sha256sums.get(name)
    if expected is None or not SHA256.fullmatch(expected):
        raise ValueError(f"{SHA256SUMS_ASSET} is missing a SHA-256 entry for {name}")
    path, checksum = download_asset(asset, tag, directory, MAX_ARCHIVE_SIZE)
    if checksum != expected:
        raise ValueError(f"Downloaded {name} does not match {SHA256SUMS_ASSET}")
    validate_archive(path, expected_magics)
    return checksum


def render_formula(version, checksums):
    platform_blocks = []
    for platform, arch_map in TARGETS.items():
        lines = [f"  on_{platform} do"]
        for arch, (name, _) in arch_map.items():
            url = f"{RELEASE_URL}/v{version}/{name}"
            lines.extend([
                f"    on_{arch} do",
                f'      url "{url}"',
                f'      sha256 "{checksums[name]}"',
                "    end",
            ])
        lines.append("  end")
        platform_blocks.append("\n".join(lines))

    sources = "\n\n".join(platform_blocks)
    return f'''class Deskdive < Formula
  desc "Native Rust desktop control agent and MCP server for AI agents"
  homepage "https://deskdive.dev/"
  version "{version}"
  license any_of: ["MIT", "Apache-2.0"]

{sources}

  def install
    bin.install "deskdive"
    doc.install "THIRD_PARTY_LICENSES" if (buildpath/"THIRD_PARTY_LICENSES").directory?
  end

  def caveats
    <<~EOS
      On macOS, grant Screen Recording and Accessibility permissions in:
        System Settings > Privacy & Security

      If macOS Gatekeeper blocks the unsigned binary, clear quarantine:
        xattr -d com.apple.quarantine "#{{opt_bin}}/deskdive"

      On KDE Plasma Wayland, authorize ScreenShot2 once:
        deskdive register

      Check readiness and connect to a coding agent:
        deskdive self-check
        deskdive doctor --json
        deskdive connect <claude-code|codex|opencode|cursor|antigravity|github-copilot>
    EOS
  end

  test do
    assert_equal "deskdive #{{version}}", shell_output("#{{bin}}/deskdive --version").strip
    assert_match '"deskdive"', shell_output("#{{bin}}/deskdive mcp --print-config --headless")
  end
end
'''


def main():
    release = latest_release()
    tag = release["tag_name"]
    version = tag.removeprefix("v")
    if FORMULA.exists():
        current = re.search(rf'^  version "({VERSION})"$', FORMULA.read_text(encoding="utf-8"), re.MULTILINE)
        if current is None:
            raise ValueError(f"Could not find the version in {FORMULA.name}")
        if version_key(version) <= version_key(current[1]):
            print(f"DeskDive {current[1]} is already packaged. Upstream reports {version}.")
            return

    assets = {asset["name"]: asset for asset in release["assets"]}
    required_archives = [
        (name, magics)
        for arch_map in TARGETS.values()
        for name, magics in arch_map.values()
    ]
    missing = ({name for name, _ in required_archives} | {SHA256SUMS_ASSET}) - assets.keys()
    if missing:
        raise ValueError(f"{tag} is missing release assets: {', '.join(sorted(missing))}")

    with TemporaryDirectory(prefix=".deskdive-", dir=FORMULA.parent) as temp:
        directory = Path(temp)
        sums_path, _ = download_asset(assets[SHA256SUMS_ASSET], tag, directory, MAX_CHECKSUMS_SIZE)
        expected_sha256sums = parse_sha256sums(sums_path.read_text(encoding="utf-8"))
        checksums = {
            name: verify_archive_asset(assets[name], tag, directory, expected_sha256sums, magics)
            for name, magics in required_archives
        }
        generated = directory / FORMULA.name
        generated.write_text(render_formula(version, checksums), encoding="utf-8")
        generated.replace(FORMULA)
    print(f"Updated Formula/{FORMULA.name} to {version}.")


if __name__ == "__main__":
    main()
