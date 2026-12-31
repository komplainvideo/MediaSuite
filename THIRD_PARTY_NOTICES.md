# Third-party notices

## Identified licenses

| Component | License |
|---|---|
| yt-dlp | Unlicense |
| Douyin fork | Unlicense |
| yt-dlp-threads | Unlicense |
| curl_cffi | MIT |
| yt-dlp-ejs | Unlicense AND MIT AND ISC |\n| BGUtil PO Token Provider | GPL-3.0 |

## Pending verification

- Kuaishou local plugin.
- BGUtil dependencies.
- FFmpeg build configuration and enabled libraries.
- Deno distribution notices.
- Other Python dependencies included in the final package.

This document is an initial inventory, not a complete legal audit.

Retain applicable upstream notices and third-party license texts.
Do not assume the license of one component applies to another.

## Poweramp External API reference

Poweramp API project:
https://github.com/maxmpz/powerampapi

API source:
https://github.com/maxmpz/powerampapi/blob/master/poweramp_api_lib/src/main/java/com/maxmpz/poweramp/player/PowerampAPI.java

License:
The API source carries a custom permissive redistribution/use grant
for widgets, plugins, applications, and other software communicating with
Poweramp on Android. It includes warranty and liability disclaimers.
Do not classify this grant as an unmodified standard BSD license.
See the repository's `LICENSE.txt` and the copyright/license header in
`PowerampAPI.java` for the applicable wording.

Copyright attribution: Maksim Petrov.

Scope clarification:
MediaSuite's `poweramp-open` currently uses the documented Poweramp
External API intent action, receiver component, and `OPEN_TO_PLAY` command
value. The API reference is recorded as an integration/interface dependency.
This entry does not assert that the local helper source was copied from
Poweramp, nor does it establish the helper's own license. The helper's
provenance and licensing remain pending.
