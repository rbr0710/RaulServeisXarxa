import asyncio
import aiohttp
from nio import AsyncClient, MatrixRoom, RoomMessageText

HOMESERVER = "http://172.30.0.10:8008"
USER_ID = "@conserge:colla.lab"
PASSWORD = "Consigna64"
OPENCODE_URL = "http://172.30.0.13:4096"
OPENCODE_PASS = "Servidor47"

async def preguntar_conserge(pregunta: str) -> str:
    auth = aiohttp.BasicAuth("opencode", OPENCODE_PASS)
    async with aiohttp.ClientSession(auth=auth) as session:
        async with session.post(f"{OPENCODE_URL}/session", json={}) as resp:
            sessio = await resp.json()
            session_id = sessio["id"]

        payload = {
            "agent": "conserge",
            "parts": [{"type": "text", "text": pregunta}]
        }
        async with session.post(f"{OPENCODE_URL}/session/{session_id}/message", json=payload) as resp:
            if resp.status != 200:
                return "El servei d'IA no està disponible ara mateix. Torna-ho a provar en uns minuts."
            data = await resp.json()
            textos = [p["text"] for p in data.get("parts", []) if p.get("type") == "text"]
            return "\n".join(textos) if textos else "No he pogut generar una resposta."

async def main():
    client = AsyncClient(HOMESERVER, USER_ID)
    await client.login(PASSWORD)

    resp_room = await client.room_resolve_alias("#conserge:colla.lab")
    conserge_room_id = resp_room.room_id
    await client.join(conserge_room_id)
    await client.sync(timeout=3000)

    async def message_callback(room: MatrixRoom, event: RoomMessageText):
        if room.room_id != conserge_room_id or event.sender == USER_ID:
            return
        resposta = await preguntar_conserge(event.body)
        await client.room_send(
            room_id=room.room_id,
            message_type="m.room.message",
            content={"msgtype": "m.text", "body": resposta}
        )

    client.add_event_callback(message_callback, RoomMessageText)
    await client.sync_forever(timeout=30000)

if __name__ == "__main__":
    asyncio.run(main())