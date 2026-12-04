"""Serve the shared Flutter app locally and reload open tabs after a successful build."""
import argparse
import json
import os
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import shutil
import subprocess
import threading
import time
from urllib.parse import urlparse
from urllib.request import url2pathname
import webbrowser

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "build" / "web-preview"


def flutter_executable():
    installed = shutil.which("flutter")
    if installed:
        return installed
    config = ROOT / ".dart_tool" / "package_config.json"
    if config.exists():
        uri = urlparse(json.loads(config.read_text(encoding="utf-8")).get("flutterRoot", ""))
        if uri.scheme == "file":
            executable = Path(url2pathname(uri.path)) / "bin" / ("flutter.bat" if os.name == "nt" else "flutter")
            if executable.is_file():
                return str(executable)


def inputs():
    files = [ROOT / "pubspec.yaml", ROOT / "pubspec.lock"]
    for folder in ("lib", "assets", "web"):
        files.extend(path for path in (ROOT / folder).rglob("*") if path.is_file())
    return {path: path.stat().st_mtime_ns for path in files if path.exists()}


class Preview(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_GET(self):
        if self.path == "/__version":
            self.send_response(200)
            self.end_headers()
            self.wfile.write(str(self.server.version).encode())
        elif self.path.split("?")[0] in ("/", "/index.html"):
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.end_headers()
            body = (Path(self.directory) / "index.html").read_bytes()
            script = """<script>setInterval(async () => {
              try { const v = await (await fetch('/__version')).text();
                if (v !== 'VERSION') location.reload(); } catch {}
            }, 1500);</script>""".replace("VERSION", str(self.server.version))
            self.wfile.write(body.replace(b"</body>", script.encode() + b"</body>"))
        else:
            super().do_GET()

    def log_message(self, *args):
        pass


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--flutter", default=flutter_executable())
    parser.add_argument("--open", action="store_true", help="Open the browser after the first build.")
    args = parser.parse_args()
    if not args.flutter:
        parser.error("Use --flutter to specify the Flutter executable.")
    os.chdir(ROOT)
    server = ThreadingHTTPServer(("127.0.0.1", args.port), lambda *a:
        Preview(*a, directory=str(OUTPUT / str(server.version % 2))))
    server.version = 0
    current = None
    try:
        while True:
            snapshot = inputs()
            if snapshot != current:
                had_packages = (ROOT / ".dart_tool" / "package_config.json").exists()
                manifest = ROOT / "pubspec.yaml"
                lockfile = ROOT / "pubspec.lock"
                resolve_packages = not had_packages or current is None or any(
                    current.get(path) != snapshot.get(path) for path in (manifest, lockfile)
                )
                current = snapshot
                target = OUTPUT / str((server.version + 1) % 2)
                command = [args.flutter, "build", "web", "--no-web-resources-cdn",
                           "--no-wasm-dry-run", "--output", str(target)]
                if not resolve_packages:
                    command.append("--no-pub")
                if subprocess.run(command).returncode == 0:
                    server.version += 1
                    if server.version == 1:
                        threading.Thread(target=server.serve_forever, daemon=True).start()
                        if args.open:
                            webbrowser.open(f"http://127.0.0.1:{args.port}")
                    print(f"Rhythmo http://127.0.0.1:{args.port} (build {server.version})", flush=True)
            time.sleep(1)
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
