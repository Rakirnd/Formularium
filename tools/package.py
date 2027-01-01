#!/usr/bin/env python3
"""Makes the zip for CurseForge: dist/Formularium-<version>.zip, with the addon folder inside.

Usage: package.py [--draft]
Stops if the addon folder has changes that are not committed (not with --draft), if a file of the .toc
is missing, or if CHANGELOG.md does not describe the version. See RELEASING.md for all steps.
"""
import re
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ADDON = "Formularium"


def git(*args):
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, encoding="utf-8", check=True).stdout


def main():
    draft = sys.argv[1:] == ["--draft"]
    if sys.argv[1:] and not draft:
        sys.exit(__doc__)
    toc = (ROOT / ADDON / f"{ADDON}.toc").read_text(encoding="utf-8")
    version = re.search(r"^## Version: (\d+\.\d+\.\d+)$", toc, re.M)[1]
    if f"## {version} " not in (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"):
        sys.exit(f"ERROR: CHANGELOG.md has no entry for {version}")
    if git("status", "--porcelain", "--", ADDON) and not draft:
        sys.exit("ERROR: the addon folder has changes that are not committed")
    # Only files that git knows, so that nothing private or temporary gets in
    files = sorted(git("ls-files", "--", ADDON).split("\n")[:-1])
    for line in toc.splitlines():
        if line and not line.startswith("#") and f"{ADDON}/{line}".replace("\\", "/") not in files:
            sys.exit(f"ERROR: {line} is in the .toc, but not in git")
    target = ROOT / "dist" / f"{ADDON}-{version}{'-draft' if draft else ''}.zip"
    target.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as archive:
        for name in files:
            archive.write(ROOT / name, name)
    print(f"{target}: {len(files)} files, {target.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
