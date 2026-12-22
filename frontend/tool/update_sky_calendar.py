#!/usr/bin/env python3
"""Fetch official USNO v4.0.1 calendar; regenerate the bundled Dart table.

Run from frontend: python3 tool/update_sky_calendar.py [--offline] [--check]
No credentials/dependencies. Raw HTTP bodies remain byte-for-byte unchanged.
2025/2029 provide neighbors; UI's supported Turkey calendar years are 2026–2028.
Moon output is Universal Time (UT); seasons explicitly UTC (tz=0,dst=false).
At the supplied minute resolution we use nominal UT as UTC for local display;
this is not a sub-second UT1→UTC conversion or an exact illumination model.
"""
import argparse
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import urllib.request
import time

ROOT = Path(__file__).resolve().parents[1]
SOURCES = ROOT / 'tool' / 'astro_sources'
OUTPUT = ROOT / 'lib' / 'discover' / 'astrology_sky_data.dart'
YEARS = range(2025, 2030)
PHASES = {'New Moon', 'First Quarter', 'Full Moon', 'Last Quarter'}


def validate(body, kind, year):
    if body.get('error') or body.get('apiversion') != '4.0.1':
        raise ValueError(f'Unexpected USNO response/version: {kind} {year}')
    key = 'phasedata' if kind == 'moon' else 'data'
    entries = body[key]
    if kind == 'moon':
        if len(entries) != body['numphases'] or not 48 <= len(entries) <= 52:
            raise ValueError('Unexpected phase count')
    elif body['tz'] != 0 or body['dst'] is not False or body['year'] != year:
        raise ValueError('Seasons must use UTC, no DST')
    result = []
    for event in entries:
        if event['year'] != year:
            raise ValueError('Wrong event year')
        stamp = f"{year:04d}-{event['month']:02d}-{event['day']:02d}T{event['time']}:00Z"
        datetime.strptime(stamp, '%Y-%m-%dT%H:%M:%SZ')
        name = event['phase'] if kind == 'moon' else event['phenom']
        if kind == 'moon' and name not in PHASES:
            raise ValueError('Unknown primary phase')
        if kind == 'moon' or name in {'Equinox', 'Solstice'}:
            result.append((stamp, name))
    if kind == 'seasons' and [int(t[0][5:7]) for t in result] != [3, 6, 9, 12]:
        raise ValueError('Missing/unsorted seasons')
    if result != sorted(set(result)):
        raise ValueError('Events must be unique and chronological')
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--offline', action='store_true', help='Use saved, hash-checked raw responses')
    parser.add_argument('--check', action='store_true', help='Verify generated table matches; do not rewrite it')
    args = parser.parse_args()
    if args.check and not args.offline:
        parser.error('--check requires --offline')
    SOURCES.mkdir(parents=True, exist_ok=True)
    manifest_path = SOURCES / 'manifest.json'
    manifest = json.loads(manifest_path.read_text()) if args.offline else {
        'documentation': 'https://aa.usno.navy.mil/data/api',
        'moon_time_basis': 'Universal Time (UT), as documented by USNO',
        'seasons_time_basis': 'UTC, tz=0, dst=false',
        'local_display': 'Turkey UTC+03, minute resolution; no sub-second UT/UTC correction',
        'supported_turkey_years': [2026, 2027, 2028],
        'neighbor_years': [2025, 2029],
        'responses': [],
    }
    gathered = {'moon': [], 'seasons': []}
    for year in YEARS:
        for kind in gathered:
            filename = f'{kind}-{year}.json'
            path = SOURCES / filename
            if args.offline:
                meta = next(x for x in manifest['responses'] if x['file'] == filename)
                raw = path.read_bytes()
                if hashlib.sha256(raw).hexdigest() != meta['sha256']:
                    raise ValueError(f'Raw source hash mismatch: {filename}')
            else:
                endpoint = f'moon/phases/year?year={year}' if kind == 'moon' else f'seasons?year={year}&tz=0&dst=false'
                url = f'https://aa.usno.navy.mil/api/{endpoint}'
                for attempt in range(3):
                    try:
                        request = urllib.request.Request(url, headers={'User-Agent': 'MergenCalendar/1.0 (offline calendar bundle)'})
                        with urllib.request.urlopen(request, timeout=60) as response:
                            raw = response.read()
                            meta = {
                                'file': filename, 'url': url, 'final_url': response.geturl(),
                                'retrieved_utc': datetime.now(timezone.utc).isoformat(timespec='seconds'),
                                'status': response.status, 'response_headers': dict(response.headers),
                                'sha256': hashlib.sha256(raw).hexdigest(),
                            }
                        break
                    except (OSError, TimeoutError):
                        if attempt == 2:
                            raise
                        time.sleep(2 * (attempt + 1))
                validate(json.loads(raw), kind, year)
                path.write_bytes(raw)
                manifest['responses'].append(meta)
                print(f"Fetched {filename}: HTTP {meta['status']}, {len(raw)} bytes, {meta['retrieved_utc']}")
            gathered[kind].extend(validate(json.loads(raw), kind, year))
    retrieved = max(x['retrieved_utc'] for x in manifest['responses'])
    lines = [
        '// GENERATED by tool/update_sky_calendar.py from real USNO responses.',
        '// See tool/astro_sources/manifest.json for URLs, headers, hashes, time basis.',
        '// Raw times: Moon Universal Time; seasons UTC. Minute resolution only.',
        f"const skyRetrievedUtc = '{retrieved}';",
        "const skyDocumentationUrl = 'https://aa.usno.navy.mil/data/api';",
        'const skySupportedFirstYear = 2026;',
        'const skySupportedLastYear = 2028;',
    ]
    for kind, events in gathered.items():
        lines.append(f'const sky{kind.title()}Records = <(String, String)>[')
        lines.extend(f"  ('{stamp}', '{name}')," for stamp, name in events)
        lines.append('];')
    generated = '\n'.join(lines) + '\n'
    if args.check:
        if OUTPUT.read_text() != generated:
            raise ValueError('Generated Dart differs from verified raw bundle')
        print('Offline hashes/schema/counts and generated Dart: exact match')
    else:
        if not args.offline:
            manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n')
        OUTPUT.write_text(generated)
    print({kind: len(entries) for kind, entries in gathered.items()})


if __name__ == '__main__':
    main()
