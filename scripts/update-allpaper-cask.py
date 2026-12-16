import hashlib
import json
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory


REPOSITORY = "gridness/allpaper"
RELEASE_URL = f"https://github.com/{REPOSITORY}/releases/download"
VERSION = r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){1,2}"
VERSION_RE = rf'^  version "({VERSION})"$'
SHA256_RE = r'^  sha256 "[0-9a-f]{64}"$'


def download_checksum(url, path):
    # Require HTTPS for both GitHub and its download redirect.
    subprocess.run([
        "curl", "--fail", "--silent", "--show-error", "--location",
        "--proto", "=https", "--proto-redir", "=https", "--tlsv1.2",
        "--connect-timeout", "15", "--max-time", "120", "--retry", "3",
        "--max-filesize", str(64 * 1024**2), "--output", str(path), url,
    ], check=True)

    with path.open("rb") as dmg_file:
        return hashlib.file_digest(dmg_file, "sha256").hexdigest()


def main():
    cask_path = Path("Casks/allpaper.rb")
    cask = cask_path.read_text()

    version_match = re.search(VERSION_RE, cask, re.MULTILINE)
    sha_match = re.search(SHA256_RE, cask, re.MULTILINE)
    if version_match is None or sha_match is None:
        raise ValueError("Could not find version and sha256 in Casks/allpaper.rb")

    release = json.loads(subprocess.check_output([
        "gh", "api", f"repos/{REPOSITORY}/releases/latest",
    ]))
    tag = re.fullmatch(rf"v({VERSION})", release["tag_name"])
    if tag is None:
        raise ValueError(f"Unexpected Allpaper release tag: {release['tag_name']!r}")
    version = tag[1]
    current_version = version_match[1]
    if tuple(map(int, version.split("."))) <= tuple(map(int, current_version.split("."))):
        print(f"Allpaper {current_version} is already packaged. Upstream reports {version}.")
        return

    asset_name = f"Allpaper_{version}_arm64.dmg"
    url = f"{RELEASE_URL}/{tag[0]}/{asset_name}"
    assets = [asset for asset in release["assets"] if asset["name"] == asset_name]
    if len(assets) != 1 or assets[0]["state"] != "uploaded" or assets[0]["browser_download_url"] != url:
        raise ValueError(f"Expected a published {asset_name} asset for {tag[0]}")

    with TemporaryDirectory() as directory:
        checksum = download_checksum(url, Path(directory) / asset_name)
    if assets[0].get("digest") and assets[0]["digest"] != f"sha256:{checksum}":
        raise ValueError(f"Downloaded {asset_name} does not match the GitHub release checksum")

    updated = re.sub(VERSION_RE, f'  version "{version}"', cask, count=1, flags=re.MULTILINE)
    updated = re.sub(SHA256_RE, f'  sha256 "{checksum}"', updated, count=1, flags=re.MULTILINE)
    cask_path.write_text(updated)
    print(f"Updated Casks/allpaper.rb to {version}.")


if __name__ == "__main__":
    main()
