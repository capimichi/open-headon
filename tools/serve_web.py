#!/usr/bin/env python3
"""Serve a Godot 4 web build locally with the headers it needs.

Godot 4's threaded web export uses SharedArrayBuffer, which browsers only
expose to cross-origin isolated pages: the server must send
`Cross-Origin-Opener-Policy: same-origin` and
`Cross-Origin-Embedder-Policy: require-corp` (a plain `python -m http.server`
does not, and the engine stops with a "SharedArrayBuffer is not defined" /
"cross-origin isolation" error).

Usage (from the project root, after exporting to build/web):

    python3 -I tools/serve_web.py [--port 8060] [--root build/web]
"""

import argparse
import functools
import http.server
import mimetypes
import os
import sys

# Python does not map these by default on every platform; Godot needs the
# wasm type for streaming compilation and the pck as binary.
mimetypes.add_type("application/wasm", ".wasm")
mimetypes.add_type("application/octet-stream", ".pck")
mimetypes.add_type("text/javascript", ".js")
mimetypes.add_type("application/manifest+json", ".webmanifest")


class Handler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cross-Origin-Resource-Policy", "same-origin")
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def log_message(self, fmt, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8060)
    parser.add_argument("--root", default="build/web")
    parser.add_argument("--bind", default="127.0.0.1")
    args = parser.parse_args()

    root = os.path.abspath(args.root)
    if not os.path.isfile(os.path.join(root, "index.html")):
        print("no index.html in %s: run the Web export first" % root,
              file=sys.stderr)
        return 1

    handler = functools.partial(Handler, directory=root)
    with http.server.ThreadingHTTPServer((args.bind, args.port), handler) as server:
        print("serving %s on http://%s:%d" % (root, args.bind, args.port))
        print("open that URL in a browser; F12 shows the engine log.")
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            print()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
