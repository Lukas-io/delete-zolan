#!/usr/bin/env python3
import argparse
import datetime
import fcntl
import json
import os
import re
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DOCS = os.path.join(ROOT, 'docs', 'api')
LOG_DIR = os.path.join(DOCS, 'log')
RAW_LOG = os.path.join(LOG_DIR, 'calls.jsonl')
PERSONA = os.environ.get('ZOLAN_PERSONA', '')
SESSION = os.path.join(DOCS, f'.session.{PERSONA}.json' if PERSONA else '.session.json')
LOCK = os.path.join(tempfile.gettempdir(), 'zolan-zcall.lock')
DEFAULT_BASE = 'https://zolan-api-production.up.railway.app'
SECRET_KEY = re.compile(r'pass|token|secret|authorization|cookie|signature|bvn|^nin$|^otp$|api_?key|(^|[a-z_])pin$', re.I)
TOKEN_KEYS = ('accessToken', 'refreshToken', 'token', 'access_token', 'refresh_token')
SHOWN_HEADERS = ('content-type', 'x-request-id', 'retry-after', 'ratelimit-limit', 'ratelimit-remaining', 'ratelimit-reset')
REDACTED = '[redacted]'


def load_session():
    if not os.path.exists(SESSION):
        return {}
    with open(SESSION) as handle:
        return json.load(handle)


def save_session(session):
    os.makedirs(DOCS, exist_ok=True)
    with open(SESSION, 'w') as handle:
        json.dump(session, handle, indent=2)
    os.chmod(SESSION, 0o600)


def redact(value, key=''):
    if isinstance(value, dict):
        return {k: redact(v, k) for k, v in value.items()}
    if isinstance(value, list):
        return [redact(item, key) for item in value]
    if key and SECRET_KEY.search(key) and isinstance(value, (str, int)) and not isinstance(value, bool):
        return REDACTED
    return value


def mask(value, session):
    text = json.dumps(value, ensure_ascii=False)
    for name in session.get('mask', []):
        private = str(session.get(name, ''))
        if len(private) >= 6:
            text = text.replace(private, '[private]')
    return json.loads(text)


def find_tokens(value, found):
    if isinstance(value, dict):
        for k, v in value.items():
            if k in TOKEN_KEYS and isinstance(v, str):
                found[k] = v
            else:
                find_tokens(v, found)
    elif isinstance(value, list):
        for item in value:
            find_tokens(item, found)
    return found


def fill(text, session):
    def swap(match):
        name = match.group(1)
        if name not in session:
            sys.exit(f'missing session value: {name}')
        return str(session[name])
    return re.sub(r'\{\{(\w+)\}\}', swap, text)


def shorten(value, limit):
    if isinstance(value, dict):
        return {k: shorten(v, limit) for k, v in value.items()}
    if isinstance(value, list):
        kept = [shorten(item, limit) for item in value[:limit]]
        if len(value) > limit:
            kept.append(f'... {len(value) - limit} more (full body in calls.jsonl)')
        return kept
    return value


def next_number():
    if not os.path.exists(RAW_LOG):
        return 1
    with open(RAW_LOG) as handle:
        return sum(1 for _ in handle) + 1


def block(title, value):
    if value in (None, {}, ''):
        return ''
    text = value if isinstance(value, str) else json.dumps(value, indent=2, ensure_ascii=False)
    kind = 'text' if isinstance(value, str) else 'json'
    return f'**{title}**\n\n```{kind}\n{text}\n```\n\n'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('method')
    parser.add_argument('path')
    parser.add_argument('--json', dest='body')
    parser.add_argument('--raw')
    parser.add_argument('--query', action='append', default=[])
    parser.add_argument('--header', action='append', default=[])
    parser.add_argument('--auth', action='store_true')
    parser.add_argument('--flow', default='probe')
    parser.add_argument('--note', default='')
    parser.add_argument('--keep', action='append', default=[])
    parser.add_argument('--show', type=int, default=1800)
    args = parser.parse_args()

    session = load_session()
    base = os.environ.get('ZOLAN_API', session.get('base', DEFAULT_BASE)).rstrip('/')
    path = fill(args.path, session)
    prefix = '' if path.startswith('/health') or path.startswith('/api-docs') else '/api/v1'
    query = dict(item.split('=', 1) for item in args.query)
    url = base + prefix + path + ('?' + urllib.parse.urlencode(query) if query else '')
    body = json.loads(fill(args.body, session)) if args.body else None
    headers = {'Accept': 'application/json', 'User-Agent': 'zolan-flow-probe'}
    if body is not None or args.raw is not None:
        headers['Content-Type'] = 'application/json'
    if args.auth:
        if 'accessToken' not in session:
            sys.exit('no accessToken in session')
        headers['Authorization'] = 'Bearer ' + session['accessToken']
    for item in args.header:
        name, value = item.split(':', 1)
        headers[name.strip()] = fill(value.strip(), session)

    data = json.dumps(body).encode() if body is not None else None
    if args.raw is not None:
        data, body = args.raw.encode(), args.raw
    request = urllib.request.Request(url, data=data, method=args.method.upper(), headers=headers)
    started = time.time()
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            status, raw, response_headers = response.status, response.read(), dict(response.headers)
    except urllib.error.HTTPError as error:
        status, raw, response_headers = error.code, error.read(), dict(error.headers)
    except (urllib.error.URLError, TimeoutError) as error:
        status, raw, response_headers = 0, str(error).encode(), {}
    elapsed = int((time.time() - started) * 1000)

    text = raw.decode('utf-8', 'replace')
    try:
        parsed = json.loads(text)
    except ValueError:
        parsed = text

    tokens = find_tokens(parsed, {})
    if tokens:
        session.update(tokens)
    for item in args.keep:
        name, dotted = item.split('=', 1)
        value = parsed
        for part in dotted.split('.'):
            value = value[int(part)] if isinstance(value, list) else value[part]
        session[name] = value
    if tokens or args.keep:
        save_session(session)

    now = datetime.datetime.now().astimezone()
    shown_headers = {k: v for k, v in response_headers.items() if k.lower() in SHOWN_HEADERS}
    record = {
        'n': 0,
        'at': now.isoformat(timespec='seconds'),
        'flow': args.flow,
        'note': args.note,
        'persona': session.get('persona'),
        'base': base,
        'method': args.method.upper(),
        'path': prefix + path,
        'query': redact(query),
        'requestHeaders': redact(headers),
        'requestBody': redact(body),
        'status': status,
        'ms': elapsed,
        'responseHeaders': shown_headers,
        'responseBody': redact(parsed),
    }
    record = mask(record, session)
    os.makedirs(LOG_DIR, exist_ok=True)
    with open(LOCK, 'w') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        number = next_number()
        record['n'] = number
        with open(RAW_LOG, 'a') as handle:
            handle.write(json.dumps(record, ensure_ascii=False) + '\n')
        write_day_log(record, args, now, base, shown_headers)

    preview = json.dumps(mask(redact(parsed), session), ensure_ascii=False) if not isinstance(parsed, str) else parsed
    kept = ', '.join(sorted(tokens)) if tokens else ''
    print(f'#{number:04d} {record["method"]} {record["path"]} -> {status} in {elapsed} ms' + (f' (saved: {kept})' if kept else ''))
    print(preview[:args.show] + (' ...' if len(preview) > args.show else ''))


def write_day_log(record, args, now, base, shown_headers):
    number, status, elapsed = record['n'], record['status'], record['ms']
    day_file = os.path.join(LOG_DIR, now.strftime('%Y-%m-%d') + '.md')
    is_new = not os.path.exists(day_file)
    with open(day_file, 'a') as handle:
        if is_new:
            handle.write(f'# API calls on {now.strftime("%Y-%m-%d")}\n\nServer: `{base}`. Secrets are redacted. Full bodies are in `calls.jsonl` (same call number).\n\n')
        handle.write(f'## #{number:04d} {record["method"]} {record["path"]} → {status} ({elapsed} ms)\n\n')
        handle.write(f'- When: {record["at"]}\n- Flow: {args.flow}\n- Persona: {record["persona"] or "none"}\n')
        if args.note:
            handle.write(f'- Why: {args.note}\n')
        handle.write('\n')
        handle.write(block('Query', record['query']))
        handle.write(block('Request headers', {k: v for k, v in record['requestHeaders'].items() if k != 'User-Agent'}))
        handle.write(block('Request body', record['requestBody']))
        handle.write(block('Response headers', shown_headers))
        handle.write(block('Response body', shorten(record['responseBody'], 5)))


if __name__ == '__main__':
    main()
