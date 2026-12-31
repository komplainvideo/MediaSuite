# -*- coding: utf-8 -*-
"""Kuaishou (Kwai) extractor plugin for yt-dlp.

Supports public share URLs (v.kuaishou.com), /short-video/<photo_id>,
and /f/ share URLs. Uses the public PC share page's Apollo state.

No login, signature generation, captcha bypass, or private API is used.
"""

import json
import re
from urllib.parse import urlparse

from yt_dlp.extractor.common import InfoExtractor
from yt_dlp.utils import ExtractorError, float_or_none, int_or_none, url_or_none


class KuaishouPluginIE(InfoExtractor):
    IE_NAME = 'kuaishou:plugin'
    IE_DESC = 'Kuaishou / Kwai public share pages (plugin)'
    _VALID_URL = (
        r'https?://(?:'
        r'(?:www\.)?kuaishou\.com/short-video/(?P<id>[0-9A-Za-z]+)'
        r'|(?:www\.)?kuaishou\.com/f/(?P<share>[^/?#]+)'
        r'|v\.kuaishou\.com/(?P<short>[^/?#]+)'
        r')(?:[/?#].*)?$'
    )
    _ID_RE = re.compile(r'(?:short-video|fw/photo)/([0-9A-Za-z]+)')
    _PHOTO_QS_RE = re.compile(r'[?&]photoId=([0-9A-Za-z]+)')
    _APOLLO_RE = re.compile(r'window\.__APOLLO_STATE__\s*=\s*')
    _IIFE_TAIL = (
        ';(function(){var s;(s=document.currentScript||document.scripts['
        '"document.scripts.length-1"]).parentNode.removeChild(s);}());'
    )

    def _real_extract(self, url):
        url_match = self._match_valid_url(url)
        video_id = url_match.group('id') if url_match else None
        parsed = urlparse(url)
        share_webpage = None

        # Resolve public share redirects and retain their SSR HTML.
        if parsed.hostname in ('v.kuaishou.com', 'v.m.chenzhongtech.com') or '/f/' in parsed.path:
            try:
                share_webpage, response = self._download_webpage_handle(
                    url, video_id or 'share',
                    note='Resolving Kuaishou share link',
                    headers={
                        'User-Agent': self._ua(),
                        'Referer': 'https://www.kuaishou.com/',
                    },
                )
                final_url = getattr(response, 'url', None)
                if not final_url:
                    final_url = response.geturl()
            except Exception as err:
                raise ExtractorError(
                    f'Unable to resolve Kuaishou share link: {err}',
                    expected=True,
                )

            match = self._ID_RE.search(final_url) or self._PHOTO_QS_RE.search(final_url)
            if match:
                video_id = match.group(1)

        if not video_id:
            raise ExtractorError(
                'Could not determine Kuaishou photo/video ID',
                expected=True,
            )

        page_url = f'https://www.kuaishou.com/short-video/{video_id}'
        webpage = share_webpage

        # The public share page may contain the complete photo object in SSR.
        photo = self._extract_ssr_photo(webpage, video_id) if webpage else None

        # Retain Apollo as a compatibility fallback for older page versions.
        state = self._extract_apollo_state(webpage) if webpage and not photo else None
        default_client = (state or {}).get('defaultClient') or {}

        if not photo and state:
            photo = self._find_photo(default_client, video_id)

        # If the share page did not expose the detail, try the canonical page.
        if not photo:
            webpage = self._download_webpage(
                page_url, video_id,
                note='Downloading Kuaishou video page',
                headers={
                    'User-Agent': self._ua(),
                    'Referer': 'https://www.kuaishou.com/',
                    'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
                },
            )

            photo = self._extract_ssr_photo(webpage, video_id)
            if not photo:
                state = self._extract_apollo_state(webpage)
                default_client = (state or {}).get('defaultClient') or {}
                if state:
                    photo = self._find_photo(default_client, video_id)

        if not photo:
            raise ExtractorError(
                'Kuaishou public page did not expose a matching video detail '
                'in SSR or Apollo data. Try a fresh public share link.',
                expected=True,
            )

        formats = self._extract_formats(photo, default_client)
        if not formats:
            raise ExtractorError(
                'Kuaishou video detail was found, but no playable media URL '
                'was available.',
                expected=True,
            )

        title = (photo.get('caption') or '').strip() or f'Kuaishou {video_id}'
        author = photo.get('_plugin_author') or photo.get('userName')

        thumbnail = url_or_none(photo.get('coverUrl'))
        if not thumbnail:
            covers = photo.get('coverUrls')
            if isinstance(covers, list) and covers:
                first = covers[0]
                thumbnail = url_or_none(
                    first.get('url') if isinstance(first, dict) else first
                )

        return {
            'id': video_id,
            'title': title,
            'description': title,
            'uploader': author,
            'thumbnail': thumbnail,
            'duration': int_or_none(photo.get('duration'), scale=1000),
            'timestamp': int_or_none(photo.get('timestamp'), scale=1000),
            'view_count': int_or_none(photo.get('viewCount')),
            'like_count': int_or_none(
                photo.get('likeCount') or photo.get('realLikeCount')
            ),
            'formats': formats,
            'webpage_url': page_url,
            'extractor': self.IE_NAME,
            'extractor_key': 'KuaishouPlugin',
            'http_headers': {
                'User-Agent': self._ua(),
                'Referer': 'https://www.kuaishou.com/',
            },
        }

    @staticmethod
    def _ua():
        return ('Mozilla/5.0 (Linux; Android 16) AppleWebKit/537.36 '
                '(KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36')

    def _extract_ssr_photo(self, webpage, video_id):
        if not webpage:
            return None

        # Parse embedded JSON objects following the literal "photo": key.
        decoder = json.JSONDecoder()
        for match in re.finditer(r'"photo"\s*:\s*', webpage):
            start = match.end()
            while start < len(webpage) and webpage[start].isspace():
                start += 1
            if start >= len(webpage) or webpage[start] != '{':
                continue

            try:
                photo, _ = decoder.raw_decode(webpage[start:])
            except (ValueError, TypeError):
                continue

            if not isinstance(photo, dict):
                continue

            if photo.get('manifest') or photo.get('mainMvUrls'):
                return photo

        return None

    def _extract_apollo_state(self, webpage):
        match = self._APOLLO_RE.search(webpage or '')
        if not match:
            return None
        raw = (webpage or '')[match.end():]
        # JSONDecoder.raw_decode safely stops before the site's trailing JS.
        try:
            state, _ = json.JSONDecoder().raw_decode(raw.lstrip())
            return state if isinstance(state, dict) else None
        except (ValueError, TypeError):
            # Some page versions append an IIFE directly after the JSON.
            end = raw.find(self._IIFE_TAIL)
            if end >= 0:
                try:
                    state = json.loads(raw[:end].rstrip().rstrip(';'))
                    return state if isinstance(state, dict) else None
                except ValueError:
                    pass
        return None

    def _find_photo(self, default_client, video_id):
        if not isinstance(default_client, dict):
            return None
        photo = default_client.get(f'VisionVideoDetailPhoto:{video_id}')
        if isinstance(photo, dict):
            return self._attach_author(photo, default_client)

        # Some page versions expose the detail only through ROOT_QUERY refs.
        for key, value in default_client.items():
            if not key.startswith('$ROOT_QUERY.') or 'visionVideoDetail' not in key:
                continue
            if video_id not in key and video_id not in repr(value):
                continue
            resolved = self._resolve_ref(value, default_client)
            if isinstance(resolved, dict) and resolved.get('__typename') == 'VisionVideoDetailPhoto':
                return self._attach_author(resolved, default_client)
            if isinstance(resolved, dict):
                for candidate in (resolved.get('photo'), resolved.get('detail')):
                    candidate = self._resolve_ref(candidate, default_client)
                    if isinstance(candidate, dict) and (
                        candidate.get('__typename') == 'VisionVideoDetailPhoto'
                        or candidate.get('photoUrl') or candidate.get('manifest')
                    ):
                        return self._attach_author(candidate, default_client)

        # Fallback: exact typename/ID object under a nonstandard Apollo key.
        for key, value in default_client.items():
            if video_id in key and isinstance(value, dict) and (
                value.get('__typename') == 'VisionVideoDetailPhoto'
                or value.get('photoUrl') or value.get('manifest')
            ):
                return self._attach_author(value, default_client)
        return None

    def _attach_author(self, photo, default_client):
        author_ref = photo.get('author')
        author = self._resolve_ref(author_ref, default_client)
        if isinstance(author, dict):
            photo['_plugin_author'] = author.get('name')
        return photo

    @staticmethod
    def _resolve_ref(value, default_client, depth=0):
        if depth > 12 or not isinstance(value, dict):
            return value
        if value.get('type') == 'id' and isinstance(value.get('id'), str):
            target = default_client.get(value['id'])
            if target is not None:
                return KuaishouPluginIE._resolve_ref(target, default_client, depth + 1)
        return value

    def _extract_formats(self, photo, default_client=None):
        default_client = default_client or {}
        candidates = []

        def resolve(value):
            return self._resolve_ref(value, default_client)

        def urls_from(value):
            value = resolve(value)

            if isinstance(value, dict):
                if isinstance(value.get('json'), dict):
                    value = value['json']
                else:
                    value = value.get('url')

            if isinstance(value, str):
                return [value]

            if isinstance(value, list):
                result = []
                for item in value:
                    item = resolve(item)
                    if isinstance(item, dict):
                        item = item.get('url')
                    if isinstance(item, str):
                        result.append(item)
                return result

            return []

        def add_manifest(manifest, default_codec):
            manifest = resolve(manifest)
            if isinstance(manifest, dict) and isinstance(manifest.get('json'), dict):
                manifest = manifest['json']
            if not isinstance(manifest, dict):
                return

            for adaptation in manifest.get('adaptationSet') or []:
                adaptation = resolve(adaptation)
                if not isinstance(adaptation, dict):
                    continue

                for rep in adaptation.get('representation') or []:
                    rep = resolve(rep)
                    if not isinstance(rep, dict):
                        continue

                    raw_codec = str(rep.get('videoCodec') or default_codec).lower()
                    if 'hevc' in raw_codec or 'h265' in raw_codec:
                        codec = 'h265'
                    elif 'avc' in raw_codec or 'h264' in raw_codec:
                        codec = 'h264'
                    else:
                        codec = default_codec

                    for media_url in urls_from(rep.get('url')):
                        if url_or_none(media_url):
                            candidates.append((media_url, rep, codec, 'primary'))

                    for media_url in urls_from(rep.get('backupUrl')):
                        if url_or_none(media_url):
                            candidates.append((media_url, rep, codec, 'backup'))

        add_manifest(photo.get('manifest'), 'h264')
        add_manifest(photo.get('manifestH265'), 'h265')

        # Use mainMvUrls only if no representation URLs were available.
        if not candidates:
            for index, item in enumerate(photo.get('mainMvUrls') or []):
                item = resolve(item)
                if isinstance(item, dict):
                    media_url = url_or_none(item.get('url'))
                    if media_url:
                        candidates.append((
                            media_url, {}, 'unknown', f'main-{index + 1}'
                        ))

        candidates.sort(key=lambda item: (
            int_or_none(item[1].get('height')) or 0,
            int_or_none(item[1].get('avgBitrate')) or 0,
            item[3] == 'primary',
            item[2] == 'h264',
        ), reverse=True)

        formats = []
        seen = set()

        for media_url, rep, codec, source in candidates:
            if media_url in seen:
                continue
            seen.add(media_url)

            height = int_or_none(rep.get('height')) or int_or_none(photo.get('height'))
            width = int_or_none(rep.get('width')) or int_or_none(photo.get('width'))
            bitrate = int_or_none(rep.get('avgBitrate'))
            suffix = '' if source == 'primary' else f'-{source}'

            fmt = {
                'url': media_url,
                'format_id': (
                    f'kuaishou-{codec}-{height or "source"}-'
                    f'{bitrate or "auto"}{suffix}'
                ),
                'ext': 'mp4',
                'protocol': 'https',
                'width': width,
                'height': height,
                'tbr': bitrate / 1000 if bitrate else None,
                'fps': float_or_none(rep.get('frameRate')),
                'filesize': int_or_none(rep.get('fileSize')),
                'format_note': rep.get('qualityType') or rep.get('qualityLabel'),
                'vcodec': (
                    'avc1' if codec == 'h264'
                    else 'hev1' if codec == 'h265'
                    else None
                ),
                'source_preference': 1 if source == 'primary' else -1,
                'http_headers': {
                    'User-Agent': self._ua(),
                    'Referer': 'https://www.kuaishou.com/',
                },
            }
            formats.append(fmt)

        return formats
