# Standard verbs (see global AGENTS.md): dev / check. No build step — the
# extension is plain JS, loaded unpacked straight from extension/.

# Open the extensions page for load-unpacked / reload
dev:
    @echo "chrome://extensions → Developer mode ON → Load unpacked → $(pwd)/extension"
    @echo "(after edits: hit the ↻ reload button on the extension card)"

# Validate the manifest and syntax-check all JS
check:
    jq -e . extension/manifest.json >/dev/null && echo "manifest.json OK"
    for f in extension/*.js; do bun build "$f" --no-bundle --outdir=/tmp/ext-check >/dev/null && echo "$f OK"; done
