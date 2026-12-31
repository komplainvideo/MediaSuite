#!/data/data/com.termux/files/usr/bin/bash

set -u

ROOT="$HOME/MediaSuite-draft-20261231"
TEST_ROOT="$(mktemp -d)"
export HOME="$TEST_ROOT/home"
FAKE_BIN="$TEST_ROOT/bin"

mkdir -p "$HOME/.cache" \
  "$HOME/bgutil-ytdlp-pot-provider/server/src" \
  "$HOME/bgutil-ytdlp-pot-provider/server/node_modules" \
  "$FAKE_BIN"

touch "$HOME/bgutil-ytdlp-pot-provider/server/src/main.ts"

cat > "$FAKE_BIN/yt-dlp" <<'FAKE'
#!/bin/sh
case " $* " in
  *" --no-plugin-dirs "*)
    echo "ERROR: This request requires a PO Token" >&2
    exit 1
    ;;
  *)
    echo "SIMULASI: retry berjalan. Tekan Ctrl+C." >&2
    exec sleep 120
    ;;
esac
FAKE

cat > "$FAKE_BIN/deno" <<'FAKE'
#!/bin/sh
exec setsid python -c '
from http.server import BaseHTTPRequestHandler, HTTPServer
class H(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200 if self.path == "/ping" else 404)
        self.end_headers()
        self.wfile.write(b"pong")
    def log_message(self, *args):
        pass
HTTPServer(("127.0.0.1", 4416), H).serve_forever()
' ../src/main.ts
FAKE

chmod +x "$FAKE_BIN/"*
export PATH="$FAKE_BIN:$PATH"

if curl -fsS --max-time 1 \
  http://127.0.0.1:4416/ping >/dev/null 2>&1; then
    echo "ABORT: port 4416 sedang digunakan."
    exit 1
fi

source "$ROOT/lib/bgutil/bgutil-ytdlp-fallback.sh"

cleanup_signal_test() {
    echo "SIGNAL TEST: menjalankan EXIT cleanup."
    bgutil_cleanup
    rm -rf "$TEST_ROOT"
    echo "SIGNAL TEST: direktori sementara dibersihkan."
}

trap cleanup_signal_test EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "Memulai simulasi."
bgutil_ytdlp_fallback https://example.invalid/video
