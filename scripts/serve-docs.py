#!/usr/bin/env python3
"""Serve the project documentation locally on a safe localhost port.

This is intentionally lightweight: it uses Python's stdlib http.server and
serves Markdown files as plain text. The index page lists the important docs.
No build step, no JavaScript, no secrets.
"""

import argparse
import http.server
import os
import socketserver
from pathlib import Path

DEFAULT_HOST = "127.0.0.1"
DEFAULT_PORT = 8088

INDEX_TEMPLATE = """<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Lennert's NixOS Edition — Local Docs Portal</title>
  <style>
    body {{ font-family: system-ui, -apple-system, sans-serif; max-width: 80ch; margin: 2rem auto; padding: 0 1rem; line-height: 1.6; }}
    h1 {{ border-bottom: 2px solid #ccc; padding-bottom: .3rem; }}
    h2 {{ margin-top: 1.8rem; }}
    ul {{ padding-left: 1.2rem; }}
    a {{ color: #0366d6; text-decoration: none; }}
    a:hover {{ text-decoration: underline; }}
    code {{ background: #f4f4f4; padding: .1rem .3rem; border-radius: 3px; }}
    .note {{ color: #666; font-size: .9rem; }}
  </style>
</head>
<body>
  <h1>Lennert's NixOS Edition — Local Docs Portal</h1>
  <p class="note">
    Serving from <code>{root}</code> on {host}:{port}.
    Markdown files are served as plain text; open them in your browser or editor.
  </p>

  <h2>Getting started</h2>
  <ul>
    <li><a href="/README.md">README.md</a> — project overview and quick start</li>
    <li><a href="/docs/GETTING_STARTED_5_MIN.md">GETTING_STARTED_5_MIN.md</a> — 5-minute introduction</li>
    <li><a href="/docs/TRY_IT_IN_KVM.md">TRY_IT_IN_KVM.md</a> — build and run the VM</li>
    <li><a href="/docs/PRODUCT_VISION.md">PRODUCT_VISION.md</a> — what this is and is not</li>
  </ul>

  <h2>Reference docs</h2>
  <ul>
    {doc_links}
  </ul>

  <h2>State and planning</h2>
  <ul>
    <li><a href="/BACKLOG.md">BACKLOG.md</a> — strategic roadmap</li>
    <li><a href="/NEXT_ACTIONS.md">NEXT_ACTIONS.md</a> — active queue</li>
    <li><a href="/STATUS.md">STATUS.md</a> — short current status</li>
    <li><a href="/docs/EVIDENCE_LOG.md">EVIDENCE_LOG.md</a> — proof ledger</li>
  </ul>

  <h2>Useful commands</h2>
  <ul>
    <li><code>lennert-system-about</code> — system summary</li>
    <li><code>lennert-doctor</code> — health check</li>
    <li><code>lennert-hw-scan</code> — hardware scan</li>
    <li><code>lennert-first-run --dry-run</code> — first-run wizard preview</li>
  </ul>
</body>
</html>
"""


def build_index(root: Path, host: str, port: int) -> str:
    docs_dir = root / "docs"
    links = []
    if docs_dir.is_dir():
        for path in sorted(docs_dir.iterdir()):
            if path.is_file() and path.suffix == ".md":
                name = path.name
                links.append(f'<li><a href="/docs/{name}">{name}</a></li>')
    if not links:
        links.append("<li>No docs/ Markdown files found.</li>")
    return INDEX_TEMPLATE.format(
        root=str(root.resolve()),
        host=host,
        port=port,
        doc_links="\n    ".join(links),
    )


def make_handler(root: Path, index_html: str):
    class DocsHandler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=str(root), **kwargs)

        def do_GET(self):
            if self.path == "/":
                self.send_response(200)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.end_headers()
                self.wfile.write(index_html.encode("utf-8"))
                return
            return super().do_GET()

        def log_message(self, fmt, *args):
            # Keep output quiet; only log errors.
            if args and args[1] and str(args[1]).startswith("4"):
                super().log_message(fmt, *args)

    return DocsHandler


def main():
    parser = argparse.ArgumentParser(
        description="Serve project documentation locally."
    )
    parser.add_argument(
        "--host",
        default=DEFAULT_HOST,
        help=f"Bind address (default: {DEFAULT_HOST}).",
    )
    parser.add_argument(
        "--port",
        type=int,
        default=DEFAULT_PORT,
        help=f"Bind port (default: {DEFAULT_PORT}).",
    )
    parser.add_argument(
        "--root",
        default=".",
        help="Repository root to serve (default: current directory).",
    )
    args = parser.parse_args()

    root = Path(args.root).resolve()
    if not (root / "flake.nix").exists():
        print(f"Warning: {root} does not look like the repo root (no flake.nix).")

    index_html = build_index(root, args.host, args.port)
    handler = make_handler(root, index_html)

    with socketserver.TCPServer((args.host, args.port), handler) as httpd:
        print(f"Serving docs at http://{args.host}:{args.port}")
        print("Press Ctrl+C to stop.")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nDocs portal stopped.")


if __name__ == "__main__":
    main()
