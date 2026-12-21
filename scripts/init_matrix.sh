#!/bin/sh
set -e

echo "Esperant que Synapse estigui llest..."
until wget -qO- http://172.30.0.10:8008/_matrix/client/versions > /dev/null 2>&1; do
  sleep 2
done
sleep 3

# Obtenir el registration_shared_secret generat a homeserver.yaml o registrar via Python
python3 - << 'EOF'
import urllib.request, json, hmac, hashlib, time

HS = "http://172.30.0.10:8008"

def req(path, data=None, token=None, method="POST"):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    body = json.dumps(data).encode() if data is not None else None
    r = urllib.request.Request(f"{HS}{path}", data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(r) as resp:
            return json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        return json.loads(e.read().decode())

EOF