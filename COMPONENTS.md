# MediaSuite Components

## Core applications

| Component | Current identification | Status |
|---|---|---|
| mediadl | ~/bin/mediadl | Inventory required |
| ytpoweramp | ~/bin/ytpoweramp | Inventory required |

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
