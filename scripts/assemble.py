"""Assemble the deployable site: copy site/ and download each app's release.

    python scripts/assemble.py <out-dir>

Needs the gh CLI, authenticated (GH_TOKEN in the workflow). Apps whose
release is still empty are skipped, and their page shows its readable
fallback.
"""

import shutil
import subprocess
import sys
import tomllib
from pathlib import Path

root = Path(__file__).resolve().parent.parent
out = Path(sys.argv[1]).resolve()
repo = "merely-made/mer3ly.net"

if out.exists():
    shutil.rmtree(out)
shutil.copytree(root / "site", out)

with open(root / "apps.toml", "rb") as f:
    apps = tomllib.load(f)["app"]

for app in apps:
    if not app["release"]:
        print(f"{app['slug']}: no release yet, skipped")
        continue
    pkg = out / app["slug"] / "pkg"
    pkg.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["gh", "release", "download", app["release"], "--repo", repo, "--dir", str(pkg)],
        check=True,
    )
    print(f"{app['slug']}: {app['release']}")
