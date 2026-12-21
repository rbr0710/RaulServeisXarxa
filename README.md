# RaulServeisXarxa

# 1. Missatgeria instantània i Conserge d'IA (feta tard)

- **Servidor Matrix (`xat` - `172.30.0.10:8008`)**
- **Client web (`element` - `172.30.0.11`, port `8080`)**
- **Client de terminal (`terminal` - `172.30.0.12`):**
- **Servidor d'IA (`ia` - `172.30.0.13`) i Bot (`bot` - `172.30.0.14`):**

- **Usuaris:** `marta` (administradora), `joan`, `laia` i `conserge`.
- **`#general`:** Sala pública on tots els membres poden llegir i escriure.
- **`#avisos`:** Sala pública on només `marta` té permisos d'escriptura (`events_default: 50`).
- **`#delegats`:** Sala privada accessible únicament mitjançant invitació.
- **`#conserge`:** Sala pública d'atenció on el bot respon dubtes sobre la plataforma.

Ha funcionat al final pero no vaig tenir temps suficient de comprovar per que DockerRates em donava 0,91.

# 2. Comprovació de seguretat a l'administració d'Icecast amb contrasenya incorrecta
$ curl.exe -I -u admin:contrasenya_falsa http://localhost:8000/admin/stats.xml
HTTP/1.0 401 Authentication Required
Server: Icecast 2.5.0

# 2. Comprovació del flux en directe MP3
$ curl -I http://localhost:8000/directe
HTTP/1.0 200 OK
Content-Type: audio/mpeg

# 3. Escoltar el directe, podcast i viedo
A VLC Media Player > Ctrl+N enganxeu l'enllaç del directe (http://localhost:8000/directe), podcast (http://localhost:8081/mitjans/episodi1.mp3) o video (http://localhost:8081/mitjans/video1.mp4) i podreu escoltar l'audio o video de les tres opcions.

Des d'el navegador:
- Directe (http://localhost:8000/directe)
- Podcast (http://localhost:8081/mitjans/episodi1.mp3) i ((http://localhost:8081/mitjans/episodi2.mp3))
- Video (http://localhost:8081/mitjans/video1.mp4)

Per subscriure un podcast, copia l'adreça del podcast (http://localhost:8081/mitjans/episodi1.mp3), després obra una aplicació de podcasts com Thunderbird i tria l'opció Afegir un canal RSS i enganxes l'enllaç.

