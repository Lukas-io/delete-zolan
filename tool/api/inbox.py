#!/usr/bin/env python3
import datetime
import html
import json
import os
import re
import secrets
import sys
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DOCS = os.path.join(ROOT, 'docs', 'api')
PERSONA = os.environ.get('ZOLAN_PERSONA', '')
SESSION = os.path.join(DOCS, f'.session.{PERSONA}.json' if PERSONA else '.session.json')
EMAIL_LOG = os.path.join(DOCS, 'log', 'emails.md')
API = 'https://api.mail.tm'
AGENT = 'zolan-flow-probe'


def call(method, path, body=None, token=None):
    headers = {'Accept': 'application/json', 'User-Agent': AGENT}
    if body is not None:
        headers['Content-Type'] = 'application/json'
    if token:
        headers['Authorization'] = 'Bearer ' + token
    data = json.dumps(body).encode() if body is not None else None
    request = urllib.request.Request(API + path, data=data, method=method, headers=headers)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return response.status, json.loads(response.read() or b'null')
    except urllib.error.HTTPError as error:
        return error.code, error.read().decode('utf-8', 'replace')


def load():
    if not os.path.exists(SESSION):
        return {}
    with open(SESSION) as handle:
        return json.load(handle)


def save(session):
    os.makedirs(DOCS, exist_ok=True)
    with open(SESSION, 'w') as handle:
        json.dump(session, handle, indent=2)
    os.chmod(SESSION, 0o600)


def members(payload):
    return payload.get('hydra:member', payload) if isinstance(payload, dict) else payload


def new(local):
    status, domains = call('GET', '/domains')
    address = f'{local}@{members(domains)[0]["domain"]}'
    password = secrets.token_hex(12)
    status, created = call('POST', '/accounts', {'address': address, 'password': password})
    if status not in (200, 201):
        sys.exit(f'could not create inbox: {status} {created}')
    status, login = call('POST', '/token', {'address': address, 'password': password})
    if status != 200:
        sys.exit(f'inbox created but login failed: {status} {login}')
    session = load()
    for stale in ('inboxUser', 'inboxSid', 'seenEmails'):
        session.pop(stale, None)
    session.update({'email': address, 'inboxPassword': password})
    save(session)
    print(address)


def plain(message):
    text = (message.get('text') or '').strip()
    if text:
        return text
    body = ' '.join(message.get('html') or [])
    body = re.sub(r'(?is)<(script|style).*?</\1>', '', body)
    body = re.sub(r'(?i)<br\s*/?>|</p>|</div>|</tr>|</h\d>', '\n', body)
    lines = [line.strip() for line in html.unescape(re.sub(r'<[^>]+>', '', body)).splitlines()]
    return '\n'.join(line for line in lines if line)


def read():
    session = load()
    status, login = call('POST', '/token', {'address': session['email'], 'password': session['inboxPassword']})
    if status != 200:
        sys.exit(f'inbox login failed: {status} {login}')
    bearer = login['token']
    seen = set(session.get('seenEmails', []))
    status, listing = call('GET', '/messages', token=bearer)
    fresh = [item for item in members(listing) if item['id'] not in seen]
    if not fresh:
        print('no new email')
        return
    os.makedirs(os.path.dirname(EMAIL_LOG), exist_ok=True)
    is_new = not os.path.exists(EMAIL_LOG)
    with open(EMAIL_LOG, 'a') as handle:
        if is_new:
            handle.write('# Emails the server sent to the persona\n\n')
        for item in reversed(fresh):
            status, message = call('GET', '/messages/' + item['id'], token=bearer)
            text = plain(message)
            sender = message.get('from', {}).get('address', '')
            received = message.get('createdAt', datetime.datetime.now().isoformat())
            subject = message.get('subject', '')
            handle.write(f'## {subject}\n\n- To: {session["email"]}\n- From: {sender}\n- Received: {received}\n\n```text\n{text}\n```\n\n')
            print(f'--- {subject} (from {sender}, {received})\n{text[:1200]}\n')
            seen.add(item['id'])
    session['seenEmails'] = sorted(seen)
    save(session)


if __name__ == '__main__':
    command = sys.argv[1] if len(sys.argv) > 1 else 'read'
    if command == 'new':
        new(sys.argv[2])
    else:
        read()
