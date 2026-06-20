# Local Documentation Portal

A lightweight, offline documentation server for the NixOS Edition. It uses Python's standard library `http.server`, so there is no build step and no JavaScript framework.

## Start the portal

```bash
make docs-portal
```

Then open <http://127.0.0.1:8088> in your browser.

The portal binds only to `127.0.0.1` (localhost) and lists the important project docs. Markdown files are served as plain text; open them in your browser or editor.

## Stop the portal

Press `Ctrl+C` in the terminal where it is running.

## Command-line options

```bash
python3 scripts/serve-docs.py --host 127.0.0.1 --port 8088 --root .
```

- `--host` — bind address (default `127.0.0.1`)
- `--port` — bind port (default `8088`)
- `--root` — repository root to serve (default current directory)

## What is included

- README.md
- docs/GETTING_STARTED_5_MIN.md
- docs/TRY_IT_IN_KVM.md
- docs/PRODUCT_VISION.md
- All Markdown files under `docs/`
- BACKLOG.md, NEXT_ACTIONS.md, STATUS.md, docs/EVIDENCE_LOG.md

## Security notes

- The portal binds to localhost only and does not expose the docs to the network.
- It is intended for local reading; it does not render Markdown to HTML.
- No secrets are served; the repo itself excludes private credentials.

## Future improvements

- Render Markdown to HTML for easier reading.
- Add a search index.
- Generate a static site that can be published as a GitHub Pages release artifact.
