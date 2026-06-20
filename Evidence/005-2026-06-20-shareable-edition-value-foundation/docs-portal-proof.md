# Local Docs Portal Proof

**Date:** 2026-06-20
**Slice:** BL-015 Shareable NixOS Edition Value Foundation

## What it is

`scripts/serve-docs.py` is a lightweight Python 3 stdlib docs server. It serves the repository root on `127.0.0.1:8088` and generates a simple HTML index page that links the important docs.

## How to start it

```bash
make docs-portal
```

## Proof

```bash
$ make docs-portal
Serving docs at http://127.0.0.1:8088
Press Ctrl+C to stop.
```

```bash
$ curl -s http://127.0.0.1:8088/ | head -20
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Lennert's NixOS Edition — Local Docs Portal</title>
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; max-width: 80ch; margin: 2rem auto; padding: 0 1rem; line-height: 1.6; }
    h1 { border-bottom: 2px solid #ccc; padding-bottom: .3rem; }
    ...
  </style>
</head>
<body>
  <h1>Lennert's NixOS Edition — Local Docs Portal</h1>
  ...
```

## Properties

- Binds only to `127.0.0.1`.
- No build step, no JavaScript framework.
- Serves Markdown files as plain text.
- No secrets are served.

## Files

- `scripts/serve-docs.py`
- `Makefile` (`docs-portal` target)
- `docs/LOCAL_DOCS_PORTAL.md`
