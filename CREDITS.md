# Credits

MediaSuite uses and integrates third-party projects.

## yt-dlp
Project: https://github.com/yt-dlp/yt-dlp

## Douyin fork
Repository: https://github.com/viking1304/yt-dlp

The available HEAD commit identifies bashonly as its commit author.
This does not imply authorship of the entire fork.

## Threads
Project: https://github.com/tribixbite/yt-dlp-threads

## Kuaishou
Original authorship and source are pending verification.

Local modifications and integration work will be documented
separately after their scope and authorship are verified.

## BGUtil PO Token Provider
Project: https://github.com/Brainicism/bgutil-ytdlp-pot-provider
Author: Brian Le
License: GPL-3.0

## Kuaishou yt-dlp extractor

The initial Kuaishou extractor prototype was developed with ChatGPT
assistance during the user's development sessions, with collaborative
testing and debugging by the user.

The active extractor evolved from that prototype. Individual authorship
of all subsequent changes has not been fully traced.

- Runtime component: `~/.config/yt-dlp/plugins/kuaishou/`
- Repository component: `components/experimental/kuaishou/plugin/`
- License: not yet established
- Redistribution: review authorship and third-party contributions first

## Local helper scripts

The following local helpers have separate provenance and licensing
reviews. No third-party authorship or license is asserted without
verification.

- `lib/bgutil/bgutil-ytdlp-fallback.sh`
- `lib/poweramp/poweramp-open`
- `lib/aria2/aria2c`
- `components/experimental/kuaishou/ksdl`

`ksdl` is a wrapper/orchestrator and is distinct from the Kuaishou
yt-dlp extractor. KS-Downloader is a separate fallback project.

The local `mediadl` and `ytpoweramp` application scripts are maintained
as part of this personal development project. Their historical source
attribution remains under review.
