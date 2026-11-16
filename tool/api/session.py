#!/usr/bin/env python3
import json
import os
import secrets
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PERSONA = os.environ.get('ZOLAN_PERSONA', '')
SESSION = os.path.join(ROOT, 'docs', 'api', f'.session.{PERSONA}.json' if PERSONA else '.session.json')


def load():
    with open(SESSION) as handle:
        return json.load(handle)


def save(session):
    with open(SESSION, 'w') as handle:
        json.dump(session, handle, indent=2)
    os.chmod(SESSION, 0o600)


def make(kind):
    if kind == 'pin':
        return ''.join(secrets.choice('0123456789') for _ in range(6))
    if kind == 'password':
        return 'Zb' + secrets.token_urlsafe(9) + '4!'
    sys.exit('kind must be pin or password')


def main():
    command, args = sys.argv[1], sys.argv[2:]
    session = load()
    if command == 'gen':
        name, kind = args
        session[name] = make(kind)
        save(session)
        print(f'{name} generated')
    elif command == 'swap':
        first, second = args
        session[first], session[second] = session[second], session[first]
        save(session)
        print(f'{first} and {second} swapped')
    elif command == 'set':
        name, value = args
        session[name] = value
        save(session)
        print(f'{name} set')
    elif command == 'names':
        print(', '.join(sorted(session)))
    else:
        sys.exit('commands: gen NAME pin|password, swap A B, set NAME VALUE, names')


if __name__ == '__main__':
    main()
