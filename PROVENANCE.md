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

## Kuaishou yt-dlp extractor

- Component path: components/experimental/kuaishou/plugin/
- Runtime path: ~/.config/yt-dlp/plugins/kuaishou/
- Active file: yt_dlp_plugins/extractor/kuaishou.py
- Size: 15036 bytes
- Initial prototype development: 16 December 2026
- Initial functional verification: 16 December 2026
- Initial prototype: ChatGPT-assisted development
- Development process: collaborative with the user
- Active file SHA-256:
  620412f5f35ee121307b4d5591ec0d939e13c16b1bb601c0e9b7c3003605cedc

The initial prototype origin is documented. Individual authorship of
subsequent modifications has not been fully traced.

The implementation uses public Kuaishou share pages and SSR/Apollo
state. No login, CAPTCHA bypass, private API, or signature-generation
implementation is claimed.

KS-Downloader is a separate project. No evidence of direct code copying
has been established; this is not a formal clean-room audit.

No explicit license has been established for this plugin. Review
authorship and third-party contributions before redistribution.

## Kuaishou wrapper and fallback

- Wrapper: components/experimental/kuaishou/ksdl
- Runtime wrapper path: ~/bin/ksdl
- KS-Downloader fallback: separate project at ~/KS-Downloader
- The wrapper relies on the Kuaishou yt-dlp extractor for extraction
  and downloading.
- The fallback is a separate dependency, not part of the extractor.
- Wrapper authorship, source provenance, and license remain under review.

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

## Local MediaSuite scripts

The following files are imported from the development device's local
`~/bin/` directory. Their hashes identify the imported snapshots; they
do not establish original authorship or licensing.

| Script | Repository path | SHA-256 |
|---|---|---|
| mediadl | `src/mediadl/mediadl` | `638341a0585a1b447124f76ed7cd5d2330bbb598ad6d8b3740a9fdc0d227dc40` |
| ytpoweramp | `src/ytpoweramp/ytpoweramp` | `50c2573f90662bb0969a2013553662048db3b661e12e2558e7d15e30d7bc81ff` |
| BGUtil fallback helper | `lib/bgutil/bgutil-ytdlp-fallback.sh` | `553dace945981001e1580ee1c9dcc8f62d28b56e6b38a5caa91c3f10a0119b68` |
| poweramp-open | `lib/poweramp/poweramp-open` | `6d71eb099a9cc22a0b51478ce32bf2b1b6a32e38c85008f0eb516cdbe81eb0e0` |
| aria2c adapter | `lib/aria2/aria2c` | `a24ab4631c47baf360489640f0533f4f5a05e7ed27dcfcbdf9f0d6ef2026a4c98` |
| ksdl | `components/experimental/kuaishou/ksdl` | `e9d31c52522bd4d654cb148217331ef570a08656ad8bec4b518f81d2ab41eeb1` |

### Pending local-script provenance

- `mediadl`: original authorship and complete source history not yet documented.
- `ytpoweramp`: original authorship and complete source history not yet documented.
- `bgutil-ytdlp-fallback.sh`: local integration helper; its own provenance and license are separate from the upstream BGUtil provider.
- `aria2c`: local adapter; original source and license remain unverified.
- `poweramp-open`: local helper; original source and license remain unverified.
- `ksdl`: experimental local reimplementation; upstream/source relationship and license remain unverified.

No license is asserted for a local script solely because it invokes,
integrates with, or communicates with a third-party project.
