"""Launch the local, Python-only Plot Studio."""

import argparse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from importlib.resources import files
import json
from pathlib import Path
from secrets import compare_digest, token_urlsafe
from tempfile import TemporaryDirectory
from threading import Timer
from urllib.parse import urlsplit
import webbrowser

import plotengine as pe

from .session import MAX_BYTES, StudioSession


def make_server(port, frontend, asset_path, manifest):
    session = StudioSession()
    route = "/" + token_urlsafe(24)
    static = {"editor.js": "text/javascript", "host.js": "text/javascript", "studio.css": "text/css"}

    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *_args):
            pass  # The local capability URL is never written to request logs.

        def send(self, status, data, content_type):
            self.send_response(status)
            self.send_header("Content-Type", content_type)
            self.send_header("Content-Length", str(len(data)))
            self.send_header("X-Content-Type-Options", "nosniff")
            self.send_header("Referrer-Policy", "no-referrer")
            self.send_header("X-Frame-Options", "DENY")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Security-Policy", "default-src 'self'; style-src 'self' 'unsafe-inline'; "
                             "script-src 'self' 'unsafe-eval'; img-src 'self' data: blob:; "
                             "object-src 'none'; frame-ancestors 'none'; base-uri 'none'")
            self.end_headers()
            self.wfile.write(data)

        def is_local(self):
            return self.headers.get("Host") == f"127.0.0.1:{self.server.server_port}"

        def do_GET(self):
            path = urlsplit(self.path).path
            if not self.is_local():
                return self.send(403, b"Local access only", "text/plain")
            if compare_digest(path, route):
                scripts = "".join(f'<script defer src="/assets/{name}"></script>' for name in manifest["scripts"])
                page = frontend.joinpath("index.html").read_text(encoding="utf-8").replace("<!-- runtime -->", scripts)
                return self.send(200, page.encode("utf-8"), "text/html; charset=utf-8")
            if path.startswith("/assets/") and (name := path[8:]) in manifest["scripts"]:
                return self.send(200, (asset_path / name).read_bytes(), "text/javascript")
            if path.startswith("/") and (name := path[1:]) in static:
                return self.send(200, frontend.joinpath(name).read_bytes(), static[name])
            self.send(404, b"Not found", "text/plain")

        def do_POST(self):
            origin = f"http://127.0.0.1:{self.server.server_port}"
            if (not self.is_local() or self.headers.get("Origin") != origin
                or not compare_digest(self.path, route)
                or self.headers.get_content_type() != "application/json"):
                return self.send(403, b"Local same-origin access only", "text/plain")
            try:
                length = int(self.headers.get("Content-Length", ""))
            except ValueError:
                length = -1
            if not 0 < length <= MAX_BYTES * 2:
                return self.send(413, b"Request too large or missing length", "text/plain")
            try:
                self.connection.settimeout(15)
                request = json.loads(self.rfile.read(length))
            except (ValueError, TimeoutError):
                return self.send(400, b"Invalid JSON request", "text/plain")
            result = session.execute(request)
            self.send(200, json.dumps(result, ensure_ascii=True, allow_nan=False).encode("ascii"), "application/json")

    server = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    return server, f"http://127.0.0.1:{server.server_port}{route}"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8812, help="Loopback port. Pass 0 to use an available port.")
    parser.add_argument("--no-browser", action="store_true", help="Print the URL without opening a browser.")
    args = parser.parse_args()
    with TemporaryDirectory(prefix="plot-studio-assets-") as folder:
        manifest = pe.Assets(folder)
        server, url = make_server(args.port, files("plotengine.studio"), Path(folder), manifest)
        with server:
            print(url, flush=True)
            if not args.no_browser:
                Timer(0.1, webbrowser.open, [url]).start()
            try:
                server.serve_forever()
            except KeyboardInterrupt:
                pass


if __name__ == "__main__":
    main()
