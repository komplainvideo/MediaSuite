# MediaSuite Component Audit

Status: DEVELOPMENT DRAFT
Date: 2026-12-31

## Core applications

| Component | Status |
|---|---|
| mediadl | Source imported; syntax check passed; functional and provenance audits pending |
| ytpoweramp | Source imported; syntax check passed; functional and provenance audits pending |

## Helpers

| Component | Status |
|---|---|
| BGUtil fallback helper | Imported; lifecycle simulations passed; live YouTube validation pending; own provenance/license pending |
| aria2c adapter | Imported; Python syntax check passed; provenance and license pending |
| poweramp-open | Imported; Bash syntax check passed; uses official Poweramp External API; helper provenance and license pending |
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
| ksdl | Functional download tested; video validated with ffprobe; experimental local reimplementation; provenance and license review pending |
| KS-Downloader fallback | Excluded from MediaSuite integration |

## Release policy

- No production release yet.
- No automatic updates on deployed devices.
- No secrets, cookies, tokens, or private configuration in Git.
- Every distributable component must have documented provenance.
