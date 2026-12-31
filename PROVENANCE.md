# Provenance

## Main yt-dlp

- Package: yt-dlp
- Version: 2026.12.22.232701dev
- Build: nightly
- Reported source commit: 525b8ebc6
- License metadata: Unlicense
- Installation: Python pip

## Douyin fork

- Repository: https://github.com/viking1304/yt-dlp
- Branch: douyin-fix
- Commit: 728fe46fbaa97d6f03efcaf9e766d4db63338b8d
- Commit author: bashonly
- Commit subject: Merge branch 'master' into 'douyin-fix'
- Clone status: shallow
- License file: Unlicense

The complete upstream ancestry has not yet been verified.

Local modification:
- yt_dlp/extractor/tiktok.py
- SHA-256:
  fd83588de328c7ba9a0dd6b5373726e1f408fda6a20ba841b50498ad9ec3d9ae

The local patch adds account identity and metadata fields.
It must be preserved and documented separately from upstream code.

## Threads plugin

- Repository: https://github.com/tribixbite/yt-dlp-threads
- Version: 0.1.0
- Commit: c4c44141cb10715f94296a808f5d89a0d24dfe94
- License: Unlicense
- Runtime status: loaded by yt-dlp

## Kuaishou plugin

- Local path: ~/.config/yt-dlp/plugins/kuaishou/
- Active file: yt_dlp_plugins/extractor/kuaishou.py
- Size: 15036 bytes
- Baseline date recorded: 2026-12-16
- Active file and baseline SHA-256:
  620412f5f35ee121307b4d5591ec0d939e13c16b1bb601c0e9b7c3003605cedc

Original author, original source and license are not verified.
Do not redistribute until provenance and licensing are established.

## BGUtil PO Token Provider

- Repository: https://github.com/Brainicism/bgutil-ytdlp-pot-provider
- Version: 2.0.2
- Commit: 26475e9d3665b972c4aeb83b4dbaafcf64b88438
- Commit author: Brian Le
- License: GNU GPL v3
- Runtime policy: on-demand fallback; stop after operation.

## Poweramp External API integration

- Local helper: `~/bin/poweramp-open`.
- Current consumer: `ytpoweramp`.
- Integration target: Poweramp Android application.
- Official API repository: https://github.com/maxmpz/powerampapi
- API reference: `poweramp_api_lib/src/main/java/com/maxmpz/poweramp/player/PowerampAPI.java`
- API documentation: `poweramp_api_lib/readme.md`
- API author/copyright holder: Maksim Petrov.
- Current helper uses:
  - Action: `com.maxmpz.audioplayer.API_COMMAND`
  - Receiver: `com.maxmpz.audioplayer/.player.PowerampAPIReceiver`
  - Integer command: `OPEN_TO_PLAY` (`20`)
  - Data URI: local audio file URI.

The official API source documents the broadcast receiver as the preferred
target for command intents. The API Activity is available when an Activity
target or foreground UI launch is required.

The helper's original author and source provenance remain unverified.
Local inspection found an older Activity-based implementation in the
December 15 backup and an active broadcast-based implementation. This
history does not establish authorship or prove that the helper was copied
from the official API repository.

No claim is made that the helper itself is licensed under the Poweramp API
license. The API license and the helper's own provenance are tracked
separately. Do not distribute the helper until its own provenance and
licensing status are resolved.
