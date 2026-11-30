#!/usr/bin/env python3
"""Serve the extracted Godot Web build only on localhost."""

from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import webbrowser


ROOT = Path(__file__).resolve().parent


class LocalWebServer(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True


class BuildHandler(SimpleHTTPRequestHandler):
    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm"}

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)


def main() -> None:
    server = None
    for port in range(8000, 8100):
        try:
            server = LocalWebServer(("127.0.0.1", port), BuildHandler)
            break
        except OSError:
            continue

    if server is None:
        raise SystemExit("Could not find an available localhost port from 8000 to 8099.")

    url = f"http://127.0.0.1:{server.server_port}/index.html"
    print(f"Naruto RPG is ready at {url}. Keep this window open; press Ctrl+C to stop.", flush=True)
    try:
        webbrowser.open(url)
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nLocal game server stopped.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
