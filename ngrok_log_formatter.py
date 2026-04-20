#!/usr/bin/env python3
# Simple ngrok tunnel inspector and log formatter.
# Usage: python ngrok_log_formatter.py

import requests
import sys

NGROK_API = 'http://127.0.0.1:4040'

def print_tunnels():
    try:
        r = requests.get(NGROK_API + '/api/tunnels', timeout=3)
        r.raise_for_status()
        data = r.json()
        tunnels = data.get('tunnels', [])
        if not tunnels:
            print('No tunnels found')
            return
        for t in tunnels:
            public = t.get('public_url')
            proto = t.get('proto')
            name = t.get('name')
            cfg = t.get('config') or {}
            addr = cfg.get('addr', '')
            print(f'Tunnel: {name}\n  public_url: {public}\n  proto: {proto}\n  local_addr: {addr}\n')
    except Exception as e:
        print('Error querying ngrok API:', e)

def print_requests(limit=20):
    try:
        r = requests.get(NGROK_API + '/api/requests/http?limit=%d' % limit, timeout=3)
        if r.status_code != 200:
            print('No request logs available (status', r.status_code, ')')
            return
        data = r.json()
        items = data.get('requests', [])
        if not items:
            print('No recent HTTP requests recorded by ngrok')
            return
        print('\nRecent HTTP requests:')
        for it in items:
            ts = it.get('timestamp')
            method = it.get('method')
            uri = it.get('uri')
            status = it.get('status')
            print(f'[{ts}] {method} {uri} -> {status}')
    except Exception as e:
        print('Could not fetch request logs (endpoint may be unavailable):', e)

if __name__ == '__main__':
    print_tunnels()
    print_requests()