# AGENTS.md

Chrome extension (Manifest V3) for Alex's own browser — installed manually
via dev-mode "Load unpacked", never published. The store-published variant
(tag-driven Web Store publish pipeline) is the `webstore-extension` template;
if the extension should reach other people or survive fresh-machine
bootstraps unattended, use that instead.

## Layout

- `extension/` — the loadable extension dir: `manifest.json` + plain JS.
  No build step by design; add one (Bun) only when the project actually
  needs TS/deps, and keep `extension/` as the built output dir if so.
- MV3 only: background logic is a service worker (event-driven, killed when
  idle — persist state in `chrome.storage`, never module globals).

## Install / dev loop

**User loads unpacked by default.** The agent prepares and verifies the extension
files, enables installation through the declared machine policy when needed,
refreshes Chrome's policies, and then gives the user the exact folder path.
Ask the user to choose **Load unpacked** and report when loading finishes.
The agent then verifies the installed version and behavior and restores any
temporary installation-policy change. Keep an existing installation and its
storage when updating; do not instruct the user to remove it first.

Automate the native file picker only when the user has explicitly handed over
uninterrupted desktop access and the browser will remain in the foreground.
If the user or another agent is using the desktop, or focus changes during an
attempt, hand the picker back to the user instead of repeatedly fighting focus.

Chrome removed the `--load-extension` flag in branded builds (137+), so
dev-mode is the ONLY install path:

1. chrome://extensions → Developer mode ON → Load unpacked → this repo's
   `extension/` dir. One-time per machine.
2. After edits: hit ↻ on the extension's card (content scripts also need a
   page reload). `just dev` prints this; `just check` validates manifest + JS.

The loaded path points at this working clone — a deliberate exception to the
"never run from a working tree" rule, because unpacked extensions are
inherently dev artifacts and Chrome offers no better hook. Two consequences:

1. **Alex's machines run a default-deny extension policy** (nix-config
   `hosts/macbook-air-chrome-policy.nix` `ExtensionSettings`, `"*"` blocked — the brew-zap
   analog), and Chrome refuses Load-unpacked WHOLESALE under it — per-ID
   `allowed` entries cannot authorize a new unpacked load; they only keep an
   already-loaded one alive. Installing therefore uses the AIRLOCK in that
   file: set `lockdown = false` → switch + restart Chrome → Load unpacked →
   add the extension's `allowed` entry → `lockdown = true` → switch +
   restart. The entry's ID is computed from the absolute source path
   (SHA-256, first 32 hex, digits remapped to a–p):
   ```bash
   python3 -c "import hashlib;p='/abs/path/to/extension';print(hashlib.sha256(p.encode()).hexdigest()[:32].translate(str.maketrans('0123456789abcdef','abcdefghijklmnop')))"
   ```
   A moved dir mints a new ID (recompute + update the entry). If the manifest
   pins a `"key"`, the ID derives from that key instead and is
   path-independent. Policy auto-install does NOT work for unpacked —
   store-published only.
2. **Every install is a manual step and MUST be documented in nix-config's
   `chrome-load-unpacked` manual step in `hosts/macbook-air.nix`** (rendered
   into MANUAL-macbook-air.md by `just manual`) so a fresh machine
   knows to redo it.

## Conventions

- Permissions: request the minimum; every `permissions`/`host_permissions`
  entry needs a comment in the manifest PR explaining why.
- Version bumps are cosmetic here (nothing consumes them) but keep
  `manifest.json` version moving with meaningful changes anyway — it's the
  only version signal Chrome shows.
- **Version label**: any popup or options page shows the public version in
  small muted text in its footer, read at run time from
  `chrome.runtime.getManifest().version` (`manifest.json` is the single
  version source) - never a hardcoded copy, no build or environment details.

## New-project checklist (delete this section when done)

1. Replace every CHANGEME (`grep -rn CHANGEME .`).
2. `just check`.
3. Load unpacked (step above) and verify the service worker logs in
   chrome://extensions → service worker → Inspect.
4. Add the extension to the `chrome-load-unpacked` manual step's body in
   nix-config `hosts/macbook-air.nix`, then `just manual`.
5. Repo: `git init && git add -A && git commit`, `gh repo create <name>
   --<public|private, ask Alex> --source . --push`, then description + topics (repo-metadata
   skill).
6. Register it in the soma `projects` table and the `projects-map` skill if
   it's a real project.
