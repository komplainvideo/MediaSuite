# BGUTIL_YTDLP_LAZY_FALLBACK

BGUTIL_SERVER_HOME="$HOME/bgutil-ytdlp-pot-provider/server"
BGUTIL_SERVER_LOG="$HOME/.cache/bgutil-pot-server.log"
BGUTIL_LOCK_FILE="$HOME/.cache/bgutil-pot.lock"

BGUTIL_SERVER_PID=""
BGUTIL_SERVER_OWNED=0
BGUTIL_LOCK_HELD=0

bgutil_is_po_token_error() {
    grep -Eiq \
        'requires? .*PO.?Token|PO.?Token.{0,100}(required|missing|not provided|unavailable|failed)|no .*PO.?Token.*(available|provided)|PO.?Token.*was not provided' \
        "$1"
}

bgutil_run_once() {
    local tmpdir fifo errfile tee_pid status

    tmpdir="$(mktemp -d)" || return 1
    fifo="$tmpdir/stderr.fifo"
    errfile="$tmpdir/stderr.log"

    mkfifo "$fifo" || {
        rm -rf "$tmpdir"
        return 1
    }

    # Tampilkan stderr secara langsung sekaligus simpan untuk pemeriksaan.
    tee "$errfile" < "$fifo" >&2 &
    tee_pid=$!

    command yt-dlp "$@" 2>"$fifo"
    status=$?

    wait "$tee_pid" 2>/dev/null || true

    BGUTIL_LAST_TMPDIR="$tmpdir"
    BGUTIL_LAST_ERROR_FILE="$errfile"

    return "$status"
}

bgutil_start_server() {
    mkdir -p "$HOME/.cache" || return 1

    for cmd in deno curl nohup flock; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "BGUTIL: perintah $cmd tidak ditemukan." >&2
            return 1
        fi
    done

    if [ ! -f "$BGUTIL_SERVER_HOME/src/main.ts" ] ||
       [ ! -d "$BGUTIL_SERVER_HOME/node_modules" ]; then
        echo "BGUTIL: instalasi server tidak ditemukan." >&2
        return 1
    fi

    if [ "$BGUTIL_LOCK_HELD" -eq 0 ]; then
        exec 9>"$BGUTIL_LOCK_FILE" || return 1
        flock -x 9 || return 1
        BGUTIL_LOCK_HELD=1
    fi

    if curl -fsS --max-time 2 \
        http://127.0.0.1:4416/ping >/dev/null 2>&1; then
        echo "BGUTIL: server sudah aktif; memakai server yang tersedia." >&2
        return 0
    fi

    echo "BGUTIL: menjalankan server PO Token..." >&2

    BGUTIL_SERVER_PID="$(
        cd "$BGUTIL_SERVER_HOME/node_modules" || exit 1
        nohup deno run \
            --allow-env \
            --allow-net \
            --allow-ffi=. \
            --allow-read=. \
            ../src/main.ts \
            >> "$BGUTIL_SERVER_LOG" 2>&1 \
            </dev/null 9>&- &
        echo $!
    )"

    if [ -z "$BGUTIL_SERVER_PID" ]; then
        echo "BGUTIL: gagal mendapatkan PID server." >&2
        return 1
    fi

    BGUTIL_SERVER_OWNED=1

    for attempt in {1..30}; do
        if curl -fsS --max-time 2 \
            http://127.0.0.1:4416/ping >/dev/null 2>&1; then
            echo "BGUTIL: server siap." >&2
            return 0
        fi
        sleep 0.5
    done

    echo "BGUTIL: server gagal siap." >&2
    tail -n 30 "$BGUTIL_SERVER_LOG" 2>/dev/null
    return 1
}

bgutil_ytdlp_fallback() {
    local status retry_status errfile

    # Percobaan pertama: tanpa plugin provider.
    bgutil_run_once --no-plugin-dirs "$@"
    status=$?
    errfile="$BGUTIL_LAST_ERROR_FILE"

    if [ "$status" -eq 0 ]; then
        rm -rf "$BGUTIL_LAST_TMPDIR"
        return 0
    fi

    if ! bgutil_is_po_token_error "$errfile"; then
        rm -rf "$BGUTIL_LAST_TMPDIR"
        return "$status"
    fi

    echo "PO Token terindikasi bermasalah; mencoba BGUTIL..." >&2

    rm -rf "$BGUTIL_LAST_TMPDIR"

    if ! bgutil_start_server; then
        echo "BGUTIL gagal diaktifkan; percobaan ulang dibatalkan." >&2
        return "$status"
    fi

    # Percobaan kedua: plugin provider aktif.
    bgutil_run_once "$@"
    retry_status=$?

    rm -rf "$BGUTIL_LAST_TMPDIR"
    return "$retry_status"
}

bgutil_cleanup() {
    if [ "$BGUTIL_SERVER_OWNED" -eq 1 ] &&
       [[ "$BGUTIL_SERVER_PID" =~ ^[0-9]+$ ]]; then

        if [ -r "/proc/$BGUTIL_SERVER_PID/cmdline" ] &&
           tr '\0' ' ' < "/proc/$BGUTIL_SERVER_PID/cmdline" |
               grep -Fq 'src/main.ts'; then
            echo "BGUTIL: menghentikan server milik skrip ini." >&2
            kill "$BGUTIL_SERVER_PID" 2>/dev/null || true
        fi
    fi

    BGUTIL_SERVER_PID=""
    BGUTIL_SERVER_OWNED=0

    if [ "$BGUTIL_LOCK_HELD" -eq 1 ]; then
        flock -u 9 2>/dev/null || true
        exec 9>&-
        BGUTIL_LOCK_HELD=0
    fi
}
