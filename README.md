# mer3ly.net

Merely's applications in the browser, built from the same code as their
desktop releases. The company site and editorial pages are
[merelyllc.com](https://merelyllc.com); this site is for running the apps.

## How an app gets here

1. Build the app's browser target in its own repository (Woodshed:
   `scripts/build-web.sh` in merely-made/woodshed).
2. `scripts/publish-app.sh <slug> <pkg-dir> <source-checkout>` attaches the
   build to a release of this repository, tagged with the source commit, and
   points `apps.toml` at it.
3. Commit and push `apps.toml`. The Pages workflow copies `site/` and
   downloads the releases `apps.toml` names. It compiles nothing.

Wasm stays out of git history; rolling back is editing one line of
`apps.toml`.

## Local preview

    python scripts/assemble.py _site
    python -m http.server -d _site 8080

Each app page has a readable description that shows when the browser has no
WebGPU or the app fails to start.

Licensed MPL-2.0.
