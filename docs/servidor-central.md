# Servidor central

El servidor central es una pieza **opcional y privada** para no repetir la clave de
AEMET en cada dispositivo. La app puede funcionar sin él con la clave local o, para
la previsión, con el XML público.

## Arquitectura

```text
App / web
   |
   | HTTPS + token familiar
   v
Apache (meteo.jlizquierdo.com)
   |
   | /aemet-api, /aemet-sh
   v
proxy.mjs (Node, solo lectura)
   |
   | X-AEMET-API-Key
   v
AEMET OpenData
```

- `server/proxy.mjs`: proxy Node 24 sin dependencias que añade la clave de AEMET,
  exige el token y limita las peticiones.
- `docker-compose.yml`: web y proxy en `127.0.0.1:8080` y `127.0.0.1:8081`.
- `docker-compose.proxy.yml`: solo el proxy, en el puerto reservado
  `127.0.0.1:22304`.
- `deploy/apache-meteo.conf`: TLS, HSTS y rutas `/aemet-*`.
- `deploy/VPS.md`: guía paso a paso del despliegue.

## Variables

| Variable | Uso |
|---|---|
| `AEMET_API_KEY` | Clave de AEMET OpenData; solo en el servidor. |
| `PROXY_TOKEN` | Token familiar que deben enviar las apps. |
| `PORT` | Puerto del proxy (8081 por defecto). |

El proxy no registra la clave ni las query strings y solo permite lectura.

## Configuración en la app

- **Ajustes → Servidor central** permite activar el modo, comprobar la URL y el
  token.
- La URL por defecto es `https://meteo.jlizquierdo.com`.
- Las releases públicas no incluyen el token: cada dispositivo lo guarda una vez en
  Ajustes.
- Si compilas la app solo para ti, puedes incluirlo; no publiques ese binario:

```bash
flutter build apk --release \
  --dart-define=AEMET_SERVER_URL=https://meteo.jlizquierdo.com \
  --dart-define=PROXY_TOKEN="$(cat ~/keystores/tolochameteo/proxy_token.txt)"
```

- La web pública pide el token una vez por navegador y usa rutas relativas al
  mismo origen.
- Sin token, las apps nativas no llaman al servidor: la previsión usa el XML público
  y las estaciones, la clave local si existe.

## Seguridad

- Todo el tráfico público va por HTTPS; HSTS activo.
- El token es un secreto familiar, no la clave de AEMET, y se puede rotar.
- Un token incrustado en un APK se puede extraer: los binarios publicados no lo
  llevan y la CI lo comprueba.
- Los contenedores escuchan solo en loopback; Apache publica el dominio.
- Sin cuentas, sin telemetría y sin almacenamiento de datos de usuario.

## Puesta en marcha rápida

```bash
export AEMET_API_KEY=...
export PROXY_TOKEN=...
docker compose up -d
```

Para el despliegue completo con Apache y HTTPS, sigue
[../deploy/VPS.md](../deploy/VPS.md).
