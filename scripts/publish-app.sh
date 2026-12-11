#!/usr/bin/env bash
# Attach an application's browser build to a release of this repository and
# point apps.toml at it.
#
#   scripts/publish-app.sh <slug> <pkg-dir> <source-checkout>
#
# <pkg-dir> holds wasm-bindgen's output (the .js, _bg.wasm and snippets/). The tag names
# the slug, the date and the source commit, so every deployed build traces to
# the commit it came from. The deploy runs on the next push of apps.toml.
set -euo pipefail

slug=$1
pkg=$2
source=$3
repo=${MER3LY_REPO:-merely-made/mer3ly.net}

here=$(cd "$(dirname "$0")/.." && pwd)
commit=$(git -C "$source" rev-parse HEAD)
dirty=$(git -C "$source" status --porcelain --untracked-files=no | head -c1)
if [ -n "$dirty" ]; then
  echo "source checkout $source has uncommitted changes; commit before publishing" >&2
  exit 1
fi
tag="$slug-$(date -u +%Y%m%d)-${commit:0:9}"

# One archive, because wasm-bindgen's output has nested snippet directories
# and release assets are flat.
archive=$(mktemp -d)/pkg.tar.gz
tar -czf "$archive" -C "$pkg" .

gh release create "$tag" "$archive" \
  --repo "$repo" \
  --title "$slug at ${commit:0:9}" \
  --notes "Browser build of $slug from $(git -C "$source" remote get-url origin) at $commit."

python - "$here/apps.toml" "$slug" "$tag" <<'EOF'
import re, sys
path, slug, tag = sys.argv[1:]
text = open(path, encoding="utf-8").read()
blocks = text.split("[[app]]")
for i, block in enumerate(blocks):
    if re.search(r'^slug = "%s"$' % re.escape(slug), block, re.M):
        blocks[i] = re.sub(r'^release = ".*"$', 'release = "%s"' % tag, block, flags=re.M)
        break
else:
    sys.exit("no app with slug %s in %s" % (slug, path))
open(path, "w", encoding="utf-8").write("[[app]]".join(blocks))
EOF
echo "released $tag; commit and push apps.toml to deploy"
