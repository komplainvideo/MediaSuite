# MediaSuite Component Audit

Status: DEVELOPMENT DRAFT
Date: 2026-12-31

## Core applications

| Component | Status |
|---|---|
| mediadl | Audit pending; production source not yet imported |
| ytpoweramp | Audit pending; production source not yet imported |

## Helpers

| Component | Status |
|---|---|
| BGUtil fallback helper | Lifecycle simulations passed; live YouTube validation pending |
| aria2c adapter | Provenance and license pending |
| poweramp-open | Uses official Poweramp External API; helper provenance and license pending |
| poweramp-notify-play | Legacy; not used by current ytpoweramp; excluded from MediaSuite |

## External dependencies

| Component | Version | License | Status |
|---|---|---|---|
| BGUtil PO Token Provider | 2.0.2 | GPL-3.0 | External dependency |
| aria2 | 1.37.0-4 | GPL-2.0-or-later | Termux package dependency |
| yt-dlp | Pinned version required | Unlicense | External dependency |
| FFmpeg | Pinned version required | Multiple licenses | External dependency |

## Experimental

| Component | Status |
|---|---|
| Kuaishou plugin | Excluded pending provenance and license |
| ksdl | Local experimental reimplementation; provenance review pending |
| KS-Downloader fallback | Excluded from MediaSuite integration |

## Release policy

- No production release yet.
- No automatic updates on deployed devices.
- No secrets, cookies, tokens, or private configuration in Git.
- Every distributable component must have documented provenance.
