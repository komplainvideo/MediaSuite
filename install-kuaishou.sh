#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

PLUGIN_SRC="$ROOT/components/experimental/kuaishou/plugin/yt_dlp_plugins/extractor/kuaishou.py"
KSDL_SRC="$ROOT/components/experimental/kuaishou/ksdl"

PLUGIN_DST="$HOME/.config/yt-dlp/plugins/kuaishou/yt_dlp_plugins/extractor/kuaishou.py"
KSDL_DST="$HOME/bin/ksdl"
OUTDIR="/storage/emulated/0/termux/termuxvid/tevikuaishou"

PLUGIN_SHA="620412f5f35ee121307b4d5591ec0d939e13c16b1bb601c0e9b7c3003605cedc"
KSDL_SHA="e3ccfc7e45516bff938dc524892f400041702d72542788a83db8e55ab773a9fd"

die() {
    printf '\nERROR: %s\n' "$*" >&2
    exit 1
}

backup_if_different() {
    local src="$1"
    local dst="$2"

    if [[ -f "$dst" ]] && ! cmp -s "$src" "$dst"; then
        local backup="${dst}.bak.$(date +%Y%m%d-%H%M%S)"
        cp -p "$dst" "$backup"
        printf 'Backup: %s\n' "$backup"
    fi
}

install_if_different() {
    local src="$1"
    local dst="$2"
    local mode="$3"

    mkdir -p "$(dirname "$dst")"

    if [[ -f "$dst" ]] && cmp -s "$src" "$dst"; then
        printf 'Tidak berubah: %s\n' "$dst"
        return
    fi

    backup_if_different "$src" "$dst"
    install -D -m "$mode" "$src" "$dst"
    printf 'Terpasang: %s\n' "$dst"
}

hash_file() {
    sha256sum "$1" | awk '{print $1}'
}

printf '%s\n' '=== KUAISHOU INSTALLER ==='

# Pastikan berjalan di Termux.
[[ -n "${PREFIX:-}" ]] || die "PREFIX Termux tidak ditemukan."
[[ "$PREFIX" == "/data/data/com.termux/files/usr" ]] ||
    die "Lingkungan bukan Termux standar."

# Periksa file sumber.
[[ -f "$PLUGIN_SRC" ]] || die "Plugin sumber tidak ditemukan."
[[ -f "$KSDL_SRC" ]] || die "ksdl sumber tidak ditemukan."

# Verifikasi integritas repository.
[[ "$(hash_file "$PLUGIN_SRC")" == "$PLUGIN_SHA" ]] ||
    die "SHA256 plugin sumber tidak cocok."

[[ "$(hash_file "$KSDL_SRC")" == "$KSDL_SHA" ]] ||
    die "SHA256 ksdl sumber tidak cocok."

# Periksa dependensi.
MISSING=()
for cmd in python yt-dlp curl ffmpeg ffprobe sha256sum install; do
    command -v "$cmd" >/dev/null 2>&1 || MISSING+=("$cmd")
done

if ((${#MISSING[@]})); then
    printf 'Dependensi belum tersedia: %s\n' "${MISSING[*]}"
    die "Lengkapi dependensi terlebih dahulu."
fi

# ksdl menggunakan path yt-dlp absolut.
[[ -x "$PREFIX/bin/yt-dlp" ]] ||
    die "yt-dlp tidak ditemukan pada PREFIX Termux."

[[ "$(command -v yt-dlp)" == "$PREFIX/bin/yt-dlp" ]] ||
    die "Path yt-dlp tidak sesuai dengan path yang digunakan ksdl."

# Pastikan penyimpanan bersama dapat ditulis.
mkdir -p "$OUTDIR" ||
    die "Tidak dapat membuat folder output. Periksa izin storage."

[[ -w "$OUTDIR" ]] ||
    die "Folder output tidak dapat ditulis. Jalankan termux-setup-storage."

# Instal kedua komponen.
install_if_different "$PLUGIN_SRC" "$PLUGIN_DST" 0644
install_if_different "$KSDL_SRC" "$KSDL_DST" 0700

# Verifikasi hasil instalasi.
[[ "$(hash_file "$PLUGIN_DST")" == "$PLUGIN_SHA" ]] ||
    die "Verifikasi plugin hasil instalasi gagal."

[[ "$(hash_file "$KSDL_DST")" == "$KSDL_SHA" ]] ||
    die "Verifikasi ksdl hasil instalasi gagal."

printf '\n%s\n' '=== INSTALASI BERHASIL ==='
printf 'Plugin : %s\n' "$PLUGIN_DST"
printf 'ksdl   : %s\n' "$KSDL_DST"
printf 'Output : %s\n' "$OUTDIR"
printf '\nTidak ada perubahan pada mediadl atau KS-Downloader.\n'
printf 'Belum dilakukan pengunduhan video.\n'
