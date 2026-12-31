#!/data/data/com.termux/files/usr/bin/bash

set -u

ROOT="$HOME/MediaSuite-draft-20261231"
SOURCE_HELPER="$ROOT/lib/bgutil/bgutil-ytdlp-fallback.sh"
TEST_ROOT="$(mktemp -d)"
TEST_HOME="$TEST_ROOT/home"
FAKE_BIN="$TEST_ROOT/bin"

cleanup_test() {
    if [ -n "${BGUTIL_TEST_PID:-}" ]; then
        kill "$BGUTIL_TEST_PID" 2>/dev/null || true
    fi
    rm -rf "$TEST_ROOT"
}

trap cleanup_test EXIT

mkdir -p \
    "$TEST_HOME/.cache" \
    "$TEST_HOME/bgutil-ytdlp-pot-provider/server/src" \
    "$TEST_HOME/bgutil-ytdlp-pot-provider/server/node_modules" \
    "$FAKE_BIN"

touch "$TEST_HOME/bgutil-ytdlp-pot-provider/server/src/main.ts"

# Fake yt-dlp:
# Percobaan pertama mensimulasikan kesalahan PO Token.
# Percobaan kedua berhasil.
cat > "$FAKE_BIN/yt-dlp" <<'FAKE'
#!/bin/sh

case " $* " in
    *" --no-plugin-dirs "*)
        echo "ERROR: This request requires a PO Token" >&2
        exit 1
        ;;
    *)
        echo "FAKE YT-DLP: retry succeeded" >&2
        exit 0
        ;;
esac
FAKE

# Fake Deno menjalankan HTTP server tiruan.
cat > "$FAKE_BIN/deno" <<'FAKE'
#!/bin/sh

if [ "${BGUTIL_TEST_START_FAIL:-0}" = 1 ]; then
    exit 1
fi

exec python -c '
# src/main.ts
from http.server import BaseHTTPRequestHandler, HTTPServer

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/ping":
            self.send_response(200)
            self.end_headers()
            self.wfile.write(b"pong")
        else:
            self.send_response(404)
            self.end_headers()

    def log_message(self, *args):
        pass

HTTPServer(("127.0.0.1", 4416), Handler).serve_forever()
'
FAKE

chmod +x "$FAKE_BIN/yt-dlp" "$FAKE_BIN/deno"

# Gunakan HOME dan PATH terisolasi.
export HOME="$TEST_HOME"
export PATH="$FAKE_BIN:$PATH"

if curl -fsS --max-time 1 \
    http://127.0.0.1:4416/ping >/dev/null 2>&1; then
    echo "ABORT: port 4416 sedang digunakan."
    exit 1
fi

source "$SOURCE_HELPER"

echo "===== TEST 1: START SERVER, RETRY, CLEANUP ====="

bgutil_ytdlp_fallback https://example.invalid/video
RESULT=$?

echo "Fallback exit: $RESULT"
echo "Owned: $BGUTIL_SERVER_OWNED"
echo "PID: $BGUTIL_SERVER_PID"

bgutil_cleanup

SERVER_STOPPED=0
for attempt in $(seq 1 10); do
    if ! curl -fsS --max-time 1 \
        http://127.0.0.1:4416/ping >/dev/null 2>&1; then
        SERVER_STOPPED=1
        break
    fi
    sleep 0.5
done

if [ "$RESULT" -eq 0 ] && [ "$SERVER_STOPPED" -eq 1 ]; then
    echo "PASS: retry berhasil dan server dibersihkan."
else
    echo "FAIL: retry atau cleanup bermasalah."
fi

echo
echo "===== TEST 2: SERVER STARTUP FAILURE ====="

export BGUTIL_TEST_START_FAIL=1

bgutil_ytdlp_fallback https://example.invalid/video
RESULT=$?

bgutil_cleanup

if [ "$RESULT" -ne 0 ]; then
    echo "PASS: startup gagal tanpa menganggap retry berhasil."
else
    echo "FAIL: startup gagal tetapi status dianggap berhasil."
fi

echo
echo "===== TEST 3: PORT STATUS ====="

if curl -fsS --max-time 1 \
    http://127.0.0.1:4416/ping >/dev/null 2>&1; then
    echo "FAIL: server masih aktif."
else
    echo "PASS: port 4416 tidak aktif."
fi

echo
echo "===== TEST COMPLETE ====="
