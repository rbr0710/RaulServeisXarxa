#!/bin/sh
set -e

echo "Esperant que Synapse estigui llest..."
until python3 -c "import urllib.request; urllib.request.urlopen('http://xat:8008/_matrix/client/versions')" > /dev/null 2>&1; do
  sleep 2
done
sleep 3

python3 - << 'EOF'
import urllib.request
import urllib.error
import json
import hmac
import hashlib
import re
import time

HS = "http://xat:8008"
CONFIG_PATH = "/xat_data/homeserver.yaml"

def req(path, data=None, token=None, method="POST"):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    body = json.dumps(data).encode() if data is not None else None
    r = urllib.request.Request(f"{HS}{path}", data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(r) as resp:
            return resp.status, json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        raw = e.read().decode()
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, {"error": raw}

# 1. Llegir registration_shared_secret de homeserver.yaml
secret = None
for _ in range(15):
    try:
        with open(CONFIG_PATH, "r", encoding="utf-8") as f:
            content = f.read()
        m = re.search(r'^registration_shared_secret:\s*["\']?([^"\'\n]+)["\']?', content, re.MULTILINE)
        if m:
            secret = m.group(1).strip()
            break
    except FileNotFoundError:
        pass
    time.sleep(2)

if not secret:
    raise RuntimeError("No s'ha trobat registration_shared_secret a " + CONFIG_PATH)

def registrar_usuari(username, password, admin=False):
    code, nonce_data = req("/_synapse/admin/v1/register", method="GET")
    nonce = nonce_data["nonce"]
    mac_obj = hmac.new(key=secret.encode("utf8"), digestmod=hashlib.sha1)
    mac_obj.update(nonce.encode("utf8"))
    mac_obj.update(b"\x00")
    mac_obj.update(username.encode("utf8"))
    mac_obj.update(b"\x00")
    mac_obj.update(password.encode("utf8"))
    mac_obj.update(b"\x00")
    mac_obj.update(b"admin" if admin else b"notadmin")
    payload = {
        "nonce": nonce,
        "username": username,
        "password": password,
        "admin": admin,
        "mac": mac_obj.hexdigest(),
    }
    status, res = req("/_synapse/admin/v1/register", data=payload)
    print(f"Registre {username}: {status} {res.get('errcode', 'OK')}")

def login(username, password):
    status, res = req("/_matrix/client/v3/login", data={
        "type": "m.login.password",
        "user": username,
        "password": password,
    })
    return res["access_token"]

def crear_sala(token, alias, name, visibility="public", preset="public_chat", initial_state=None):
    data = {
        "room_alias_name": alias,
        "name": name,
        "visibility": visibility,
        "preset": preset,
    }
    if initial_state:
        data["initial_state"] = initial_state
    status, res = req("/_matrix/client/v3/createRoom", data=data, token=token)
    if status == 200:
        return res["room_id"]
    status2, res2 = req(f"/_matrix/client/v3/directory/room/%23{alias}%3Acolla.lab", method="GET")
    return res2.get("room_id")

def unir_sala(token, room_id):
    req(f"/_matrix/client/v3/join/{room_id}", data={}, token=token)

def enviar_missatge(token, room_id, text):
    txn = str(int(time.time() * 1000))
    req(
        f"/_matrix/client/v3/rooms/{room_id}/send/m.room.message/{txn}",
        data={"msgtype": "m.text", "body": text},
        token=token,
        method="PUT",
    )

# 2. Registrar comptes
registrar_usuari("marta", "Moneda91", admin=True)
registrar_usuari("joan", "Pissarra22", admin=False)
registrar_usuari("laia", "Tauler37", admin=False)
registrar_usuari("conserge", "Consigna64", admin=False)

# 3. Iniciar sessió
tok_marta = login("marta", "Moneda91")
tok_joan = login("joan", "Pissarra22")
tok_laia = login("laia", "Tauler37")
tok_conserge = login("conserge", "Consigna64")

# 4. Crear sales i permisos
id_general = crear_sala(tok_marta, "general", "General", visibility="public", preset="public_chat")
id_avisos = crear_sala(
    tok_marta,
    "avisos",
    "Avisos",
    visibility="public",
    preset="public_chat",
    initial_state=[{
        "type": "m.room.power_levels",
        "state_key": "",
        "content": {
            "events_default": 50,
            "state_default": 50,
            "ban": 50,
            "kick": 50,
            "redact": 50,
            "invite": 50,
            "users": {"@marta:colla.lab": 100}
        }
    }]
)
id_delegats = crear_sala(tok_marta, "delegats", "Delegats", visibility="private", preset="private_chat")
id_conserge = crear_sala(tok_marta, "conserge", "Conserge", visibility="public", preset="public_chat")

# 5. Unir els usuaris a les sales públiques
for tok in (tok_joan, tok_laia, tok_conserge):
    unir_sala(tok, id_general)
    unir_sala(tok, id_conserge)

for tok in (tok_joan, tok_laia):
    unir_sala(tok, id_avisos)

# 6. Missatge inicial des del terminal a #general
enviar_missatge(tok_joan, id_general, "Bon dia des del terminal")
print("Inicialització Matrix completada correctament!")
EOF

# Mantenir el contenidor actiu
tail -f /dev/null