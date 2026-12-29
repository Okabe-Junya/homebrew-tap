#!/usr/bin/env python3
"""Rewrites casks and formulae to their project's latest GitHub release.

Usage: bump.py <file>...

The project is read from the file's own release download URL, and each
checksum from the digest GitHub reports for the asset that URL names. A file
is left alone when the latest release is not newer, or when it lacks an asset
the file downloads (a release published before its assets were attached).
Each rewritten file is committed on its own; pushing is left to the caller.
"""

import json
import re
import subprocess
import sys
from pathlib import Path

DOWNLOAD = re.compile(
    r'url "https://github\.com/(?P<repo>[^/"]+/[^/"]+)/releases/download/[^"]*/(?P<asset>[^/"]+)"'
)
VERSION = re.compile(r'^\s*version "(?P<version>[^"]+)"', re.MULTILINE)
SHA256 = re.compile(r'sha256 "[0-9a-f]{64}"')
DIGEST_PREFIX = "sha256:"


def numeric(version: str) -> tuple[int, ...]:
    return tuple(int(part) for part in version.split("."))


def latest_release(repo: str) -> tuple[str, dict[str, str]]:
    """Returns the latest release's version and the SHA-256 of each of its assets."""
    output = subprocess.run(
        ["gh", "api", f"repos/{repo}/releases/latest"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    release = json.loads(output)
    checksums = {
        asset["name"]: asset["digest"].removeprefix(DIGEST_PREFIX)
        for asset in release["assets"]
        if (asset.get("digest") or "").startswith(DIGEST_PREFIX)
    }
    return release["tag_name"].removeprefix("v"), checksums


def rewrite(text: str, current: str, latest: str, checksums: dict[str, str]) -> str | None:
    """Returns `text` at version `latest`, or None if an asset it downloads is missing."""
    lines = [
        line.replace(current, latest) if 'version "' in line or 'url "' in line else line
        for line in text.splitlines(keepends=True)
    ]
    unpaired = [index for index, line in enumerate(lines) if SHA256.search(line)]
    for index, line in enumerate(lines):
        download = DOWNLOAD.search(line)
        if not download:
            continue
        checksum = checksums.get(download["asset"].replace("#{version}", latest))
        if checksum is None:
            return None
        if not unpaired:
            raise ValueError("a download URL has no sha256 line")
        # A cask puts the checksum above its URL, a formula below.
        nearest = min(unpaired, key=lambda candidate: abs(candidate - index))
        lines[nearest] = SHA256.sub(f'sha256 "{checksum}"', lines[nearest])
        unpaired.remove(nearest)
    if unpaired:
        raise ValueError("a sha256 line has no download URL")
    return "".join(lines)


def bump(path: Path) -> None:
    text = path.read_text()
    version = VERSION.search(text)
    download = DOWNLOAD.search(text)
    if not version or not download:
        raise ValueError(f"{path}: no version or GitHub release URL found")
    current = version["version"]
    latest, checksums = latest_release(download["repo"])
    if numeric(latest) <= numeric(current):
        print(f"{path}: {current} is the latest release")
        return
    rewritten = rewrite(text, current, latest, checksums)
    if rewritten is None:
        print(f"::notice::{path}: release {latest} lacks an asset this file downloads; skipped")
        return
    path.write_text(rewritten)
    message = f"chore: update {path.stem} to v{latest}"
    subprocess.run(["git", "commit", "--quiet", "-m", message, "--", str(path)], check=True)
    print(f"{path}: {current} -> {latest}")


if __name__ == "__main__":
    for argument in sys.argv[1:]:
        bump(Path(argument))
