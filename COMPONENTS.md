# MediaSuite Components

## Core applications

| Component | Current identification | Status |
|---|---|---|
| mediadl | src/mediadl/mediadl | Imported; functional audit pending |
| ytpoweramp | src/ytpoweramp/ytpoweramp | Imported; functional audit pending |

## Download engines

| Component | Current identification | Status |
|---|---|---|
| Main yt-dlp | 2026.12.22.232701dev | Identified |
| Douyin fork | viking1304/yt-dlp | Identified |
| TikTok/Douyin local patch | SHA-256 recorded | Identified |

## Plugins

| Component | Version / identification | Status |
|---|---|---|
| Threads | 0.1.0 | Loaded |
| Kuaishou | Local plugin, 15036 bytes | EXCLUDED - provenance/license pending |

## Supporting dependencies

| Component | Version |
|---|---|
| Python | 3.14.11 |
| FFmpeg | 9.1 |
| Deno | 2.9.10 |
| curl_cffi | 0.16.3 |
| yt-dlp-ejs | 0.9.0 |
| yt-dlp-threads | 0.1.0 |

Versions above describe the development device, not a
validated release compatibility matrix.

## Optional services

| Component | Version | Status |
|---|---|---|
| BGUtil PO Token provider | 2.0.2 | Optional, on-demand only |

- BGUtil PO Token fallback.
- Must start only when needed.
- Must stop after the operation.
- Never leave an unnecessary background listener running.

## Local helper scripts

| Component | Repository path | Status |
|---|---|---|
| BGUtil fallback helper | lib/bgutil/bgutil-ytdlp-fallback.sh | Imported; lifecycle simulations passed; live validation pending |
| Poweramp launcher | lib/poweramp/poweramp-open | Imported; provenance and license pending |
| aria2c adapter | lib/aria2/aria2c | Imported; provenance and license pending |
| Kuaishou downloader | components/experimental/kuaishou/ksdl | Experimental; provenance review pending |

These are local helper scripts, not the upstream projects they integrate
with. Their provenance and licensing must be assessed independently.
