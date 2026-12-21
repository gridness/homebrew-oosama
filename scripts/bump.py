#!/usr/bin/env python3
"""Update a Homebrew formula or cask version, URLs, and SHA-256 checksums."""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path
from tempfile import NamedTemporaryFile

VERSION_RE = r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){1,2}"
SHA256_RE = r"[0-9a-f]{64}"
REPO_RE = r"[A-Za-z0-9._-]+/[A-Za-z0-9._-]+"
TAG_RE = r"[A-Za-z0-9._+-]+"

VERSION_LINE_RE = re.compile(rf'^(\s*version\s+")({VERSION_RE})(")$')
SHA_LINE_RE = re.compile(rf'^(\s*sha256\s+")({SHA256_RE})(")$')
URL_LINE_RE = re.compile(r'^(\s*url\s+")([^"]+)(".*)$')
URL_VERSION_RE = re.compile(rf"/releases/download/v?({VERSION_RE})/")
HEREDOC_START_RE = re.compile(r"<<[~-]?'?([A-Z_][A-Z0-9_]*)'?")
BLOCK_OPEN_RE = re.compile(
    r"^\s*(?:(livecheck|test)\s+do\b|def\s+\w+|(?:if|unless|case|class|module)\b|.*\bdo(?:\s*\|[^|]*\|)?\s*$)"
)
BLOCK_END_RE = re.compile(r"^\s*end\b")


def parse_version(raw: str) -> tuple[int, int, int]:
    parts = [int(p) for p in raw.split(".")]
    return tuple((*parts, 0, 0)[:3])


def write_github_output(output_path: str | None, values: dict[str, str]) -> None:
    if not output_path:
        return
    with Path(output_path).open("a", encoding="utf-8") as fh:
        for key, value in values.items():
            if "\n" in value or "\r" in value:
                raise ValueError(f"Multiline output not allowed for {key!r}")
            fh.write(f"{key}={value}\n")


def resolve_tap_file(repo_root: Path, relative_path: str) -> Path:
    rel = Path(relative_path)
    if rel.is_absolute() or ".." in rel.parts:
        raise ValueError(f"Refusing unsafe path: {relative_path!r}")
    if len(rel.parts) < 2 or rel.parts[0] not in ("Casks", "Formula") or rel.suffix != ".rb":
        raise ValueError(f"Target must be under Casks/*.rb or Formula/*.rb, got: {relative_path!r}")
    resolved_root = repo_root.resolve()
    resolved_file = (resolved_root / rel).resolve()
    if resolved_root not in resolved_file.parents:
        raise ValueError(f"Path escapes tap root: {relative_path!r}")
    if not resolved_file.is_file():
        raise FileNotFoundError(f"Tap file does not exist: {relative_path}")
    return resolved_file


def fetch_json(endpoint: str, override_file: str | None) -> dict:
    if override_file:
        return json.loads(Path(override_file).read_text(encoding="utf-8"))
    raw = subprocess.check_output(["gh", "api", endpoint], text=True)
    return json.loads(raw)


def scan_stanzas(lines: list[str]) -> tuple[list[tuple[int, re.Match[str]]], list[tuple[int, int, re.Match[str]]], list[tuple[int, int, re.Match[str]]]]:
    """Return (version_matches, url_matches, sha_matches) outside livecheck/test/heredocs.

    Each url/sha entry is (line_index, scope_id, match).
    """
    version_matches: list[tuple[int, re.Match[str]]] = []
    url_matches: list[tuple[int, int, re.Match[str]]] = []
    sha_matches: list[tuple[int, int, re.Match[str]]] = []

    heredoc_delim: str | None = None
    scope_stack: list[tuple[int, str]] = [(0, "root")]
    next_scope_id = 1

    for idx, line in enumerate(lines):
        if heredoc_delim is not None:
            if re.match(rf"^\s*{re.escape(heredoc_delim)}\s*$", line):
                heredoc_delim = None
            continue

        stripped = line.strip()
        if stripped.startswith("#"):
            continue

        hd = HEREDOC_START_RE.search(line)
        if hd:
            heredoc_delim = hd.group(1)

        if BLOCK_END_RE.match(line):
            if len(scope_stack) > 1:
                scope_stack.pop()
            continue

        open_match = BLOCK_OPEN_RE.match(line)
        if open_match:
            kind = open_match.group(1) or ("def" if stripped.startswith("def ") else "block")
            scope_stack.append((next_scope_id, kind))
            next_scope_id += 1
            continue

        ignored = any(kind in ("livecheck", "test", "def") for _, kind in scope_stack)
        if ignored:
            continue

        scope_id = scope_stack[-1][0]

        vm = VERSION_LINE_RE.match(line)
        if vm:
            version_matches.append((idx, vm))
            continue

        um = URL_LINE_RE.match(line)
        if um:
            url_matches.append((idx, scope_id, um))
            continue

        sm = SHA_LINE_RE.match(line)
        if sm:
            sha_matches.append((idx, scope_id, sm))
            continue

    return version_matches, url_matches, sha_matches


def pair_urls_and_shas(
    url_matches: list[tuple[int, int, re.Match[str]]],
    sha_matches: list[tuple[int, int, re.Match[str]]],
) -> list[tuple[tuple[int, int, re.Match[str]], tuple[int, int, re.Match[str]]]]:
    if not sha_matches:
        raise ValueError("Could not find any sha256 stanza in file.")
    if len(url_matches) != len(sha_matches):
        raise ValueError(
            f"Mismatched url ({len(url_matches)}) and sha256 ({len(sha_matches)}) stanza counts."
        )
    if len(sha_matches) == 1:
        return [(url_matches[0], sha_matches[0])]

    by_scope_url: dict[int, list[tuple[int, int, re.Match[str]]]] = {}
    by_scope_sha: dict[int, list[tuple[int, int, re.Match[str]]]] = {}
    for item in url_matches:
        by_scope_url.setdefault(item[1], []).append(item)
    for item in sha_matches:
        by_scope_sha.setdefault(item[1], []).append(item)

    if set(by_scope_url.keys()) != set(by_scope_sha.keys()):
        raise ValueError("Each multi-artifact url stanza must share a block with its sha256 stanza.")

    pairs = []
    for scope_id in sorted(by_scope_url.keys()):
        urls = by_scope_url[scope_id]
        shas = by_scope_sha[scope_id]
        if len(urls) != 1 or len(shas) != 1:
            raise ValueError(
                f"Expected exactly 1 url and 1 sha256 per block, found {len(urls)} urls and {len(shas)} sha256s."
            )
        pairs.append((urls[0], shas[0]))
    return pairs


def resolve_asset_digest(release: dict, target_url: str) -> str:
    assets = release.get("assets") or []
    filename = target_url.rsplit("/", 1)[-1]

    matches = [a for a in assets if a.get("browser_download_url") == target_url]
    if not matches:
        matches = [a for a in assets if a.get("name") == filename]
    if len(matches) != 1:
        available = sorted(a.get("name", "") for a in assets)
        raise ValueError(
            f"Expected 1 release asset matching {filename!r} ({target_url}), "
            f"found {len(matches)}. Available: {available}"
        )

    asset = matches[0]
    state = asset.get("state")
    if state is not None and state != "uploaded":
        raise ValueError(f"Release asset {filename!r} is not uploaded (state={state!r}).")

    digest = asset.get("digest") or ""
    if not re.fullmatch(rf"sha256:{SHA256_RE}", digest):
        raise ValueError(f"Release asset {filename!r} is missing a valid sha256 digest: {digest!r}")
    return digest.removeprefix("sha256:")


def rewrite_url(raw_url: str, current_version: str, new_version: str) -> tuple[str, str]:
    """Return (updated_ruby_url, resolved_download_url)."""
    if "#{version}" in raw_url:
        return raw_url, raw_url.replace("#{version}", new_version)
    if current_version in raw_url:
        updated = raw_url.replace(current_version, new_version)
        return updated, updated
    raise ValueError(
        f"URL {raw_url!r} contains neither '#{{version}}' nor current version {current_version!r}."
    )


def bump_file(
    repo_root: Path,
    relative_file: str,
    raw_version: str,
    sha256: str = "",
    source_repo: str = "",
    tag: str = "",
    require_latest: bool = False,
    release_json: str | None = None,
    latest_json: str | None = None,
) -> tuple[bool, str, str]:
    file_path = resolve_tap_file(repo_root, relative_file)
    stem = file_path.stem
    version = raw_version.strip()
    if version.startswith("v"):
        version = version[1:]

    if not re.fullmatch(VERSION_RE, version):
        print(f"::notice::Skipping Homebrew bump for non-stable version {raw_version!r}.")
        return False, version, stem

    if sha256 and not re.fullmatch(SHA256_RE, sha256):
        raise ValueError(f"Invalid SHA-256 digest: {sha256!r}")

    if source_repo and not re.fullmatch(REPO_RE, source_repo):
        raise ValueError(f"Invalid source repository: {source_repo!r}")

    effective_tag = tag.strip() or f"v{version}"
    if not re.fullmatch(TAG_RE, effective_tag):
        raise ValueError(f"Invalid release tag: {effective_tag!r}")

    original = file_path.read_text(encoding="utf-8")
    lines = original.splitlines()
    trailing_newline = original.endswith("\n")

    version_matches, url_matches, sha_matches = scan_stanzas(lines)
    if len(version_matches) > 1:
        raise ValueError(f"Found multiple version stanzas in {relative_file}.")

    pairs = pair_urls_and_shas(url_matches, sha_matches)

    if sha256 and len(pairs) > 1:
        raise ValueError(
            f"Cannot pass a single --sha256 for multi-artifact file {relative_file} ({len(pairs)} artifacts)."
        )

    if version_matches:
        current_version = version_matches[0][1].group(2)
    else:
        url_ver = URL_VERSION_RE.search(pairs[0][0][2].group(2))
        if not url_ver:
            raise ValueError(f"Could not determine current version from {relative_file}.")
        current_version = url_ver.group(1)

    if parse_version(version) < parse_version(current_version):
        print(f"::notice::Skipping downgrade of {relative_file} from {current_version} to {version}.")
        return False, version, stem

    needs_release_api = (not sha256) or require_latest
    if needs_release_api and not source_repo and not release_json:
        raise ValueError("--source-repo is required when resolving checksums or checking latest release.")

    if require_latest:
        latest = fetch_json(f"repos/{source_repo}/releases/latest", latest_json)
        latest_tag = latest.get("tag_name")
        if latest_tag != effective_tag:
            print(
                f"::notice::Skipping {relative_file}: latest release in {source_repo} is "
                f"{latest_tag!r}, not {effective_tag!r}."
            )
            return False, version, stem

    release = None
    if not sha256:
        release = fetch_json(f"repos/{source_repo}/releases/tags/{effective_tag}", release_json)

    new_lines = list(lines)

    if version_matches:
        v_idx, vm = version_matches[0]
        new_lines[v_idx] = f"{vm.group(1)}{version}{vm.group(3)}"

    for (u_idx, _, um), (s_idx, _, sm) in pairs:
        updated_ruby_url, resolved_url = rewrite_url(um.group(2), current_version, version)
        new_lines[u_idx] = f"{um.group(1)}{updated_ruby_url}{um.group(3)}"
        new_sha = sha256 if sha256 else resolve_asset_digest(release, resolved_url)
        new_lines[s_idx] = f"{sm.group(1)}{new_sha}{sm.group(3)}"

    updated = "\n".join(new_lines) + ("\n" if trailing_newline else "")
    if updated == original:
        print(f"{relative_file} is already up to date at {version}.")
        return False, version, stem

    with NamedTemporaryFile("w", encoding="utf-8", dir=file_path.parent, delete=False) as tmp:
        tmp.write(updated)
        tmp_path = Path(tmp.name)
    tmp_path.replace(file_path)

    print(f"Updated {relative_file} from {current_version} to {version}.")
    return True, version, stem


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Bump a Homebrew formula or cask in place.")
    parser.add_argument("--file", required=True, help="Relative path (Casks/*.rb or Formula/*.rb)")
    parser.add_argument("--version", required=True, help="Target release version (with or without leading v)")
    parser.add_argument("--sha256", default="", help="Optional SHA-256 override for single-artifact files")
    parser.add_argument("--source-repo", default="", help="GitHub owner/repo for release asset lookup")
    parser.add_argument("--tag", default="", help="GitHub release tag (defaults to v<version>)")
    parser.add_argument("--require-latest", action="store_true", help="Skip if tag is not the latest release")
    parser.add_argument("--tap-root", type=Path, default=Path.cwd(), help="Homebrew tap root directory")
    parser.add_argument("--release-json", default=None, help="Local release JSON file (testing)")
    parser.add_argument("--latest-json", default=None, help="Local latest-release JSON file (testing)")
    parser.add_argument("--github-output", default=None, help="Path to GITHUB_OUTPUT file")
    args = parser.parse_args(argv)

    changed, version, stem = bump_file(
        repo_root=args.tap_root,
        relative_file=args.file,
        raw_version=args.version,
        sha256=args.sha256,
        source_repo=args.source_repo,
        tag=args.tag,
        require_latest=args.require_latest,
        release_json=args.release_json,
        latest_json=args.latest_json,
    )
    write_github_output(
        args.github_output,
        {
            "changed": "true" if changed else "false",
            "version": version,
            "name": stem,
        },
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"::error::{exc}", file=sys.stderr)
        raise SystemExit(1)
