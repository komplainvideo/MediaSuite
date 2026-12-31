# BGUtil Integration

Status: DEVELOPMENT DRAFT

## Upstream dependency

Project:
https://github.com/Brainicism/bgutil-ytdlp-pot-provider

Version: 2.0.2
Tag: 2.0.2
Commit: 26475e9d3665b972c4aeb83b4dbaafcf64b88438
License: GPL-3.0

## Local integration helper

File: bgutil-ytdlp-fallback.sh

SHA-256:
553dace945981001e1580ee1c9dcc8f62d28b56e6b38a5caa91c3f10a0119b68

The helper attempts yt-dlp without plugin directories first.
It starts the BGUtil provider only when a PO Token error is detected.

## Runtime requirements

- yt-dlp
- Deno
- curl
- flock
- nohup
- mkfifo
- tee
- BGUtil server installation at the configured path

## Important

The helper currently expects the BGUtil server at:

$HOME/bgutil-ytdlp-pot-provider/server

The final MediaSuite installer must configure this path
without overwriting unrelated user installations.

No automatic update is performed by this integration.
