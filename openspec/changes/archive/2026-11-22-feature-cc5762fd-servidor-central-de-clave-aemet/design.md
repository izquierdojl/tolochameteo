# Design

## Arquitectura

```
App nativa ── HTTPS + X-Tolocha-Token ──┐
Web (mismo origen) ─────────────────────┤
                                        ▼
                              Apache (TLS, meteo.jlizquierdo.com)
                                 ├── /            → web:8080
                                 └── /aemet-*     → proxy:8081
                                                      │ AEMET_API_KEY
                                                      ▼
                                              AEMET OpenData/XML/radar
```

- Web y proxy escuchan solo en `127.0.0.1`; Apache publica ambos.
- La app nativa usa `https://meteo.jlizquierdo.com/aemet-api` y
  `.../aemet-sh`; la web usa rutas relativas `/aemet-api` y `/aemet-sh`, por lo que
  comparte origen y no hay CORS.
- XML y radar son públicos (no exponen la clave); la web los consume a través del
  proxy para evitar CORS.

## Proxy

- `server/proxy.mjs` sin dependencias, Node 24.
- Rutas:
  - `/aemet-api/*` → `https://opendata.aemet.es/opendata/api/*` + `api_key`.
  - `/aemet-sh/*` → `https://opendata.aemet.es/opendata/sh/*`.
  - `/aemet-xml/*` → `https://www.aemet.es/xml/*`.
  - `/aemet-eltiempo/*` → `https://www.aemet.es/es/api-eltiempo/*`.
  - `/healthz`.
- `/aemet-api` y `/aemet-sh` requieren `X-Tolocha-Token` (comparación en tiempo
  constante). Sin token: 401 con `X-Tolocha-Error: token`.
- Solo GET/HEAD; rate limit por IP; timeout de 25 s; errores 502.
- No se registra la query (puede contener `api_key`); solo método, ruta y estado.
- CORS opcional con `ALLOWED_ORIGIN`; en el VPS el origen es el mismo.
- `AEMET_API_KEY` se valida como JWT al arrancar; `PROXY_TOKEN` exige 16+ caracteres.

## App

- `AemetCliente` añade `baseUrlDatos`, `token`, `claveEnServidor`.
  - En modo servidor no exige clave local ni envía `api_key`.
  - Envía `X-Tolocha-Token` en todas las peticiones.
  - Reescribe el `datos` de AEMET (`/opendata/sh/...`) a `baseUrlDatos`.
  - `puedeConsultarApi = claveEnServidor || tieneClave`; la previsión intenta
    OpenData si hay servidor o clave y cae al XML si falla.
- `ConfiguracionController` guarda `servidor_activo`, `servidor_url`,
  `servidor_token`; aplica las bases al cliente y valida URL/token.
- La web con `AEMET_API_BASE` relativo activa el modo servidor por defecto y pide el
  token; la URL puede quedar vacía (mismo origen).
- La compilación usa `https://meteo.jlizquierdo.com` como `AEMET_SERVER_URL` por
  defecto; se puede sobrescribir con `--dart-define` o en Ajustes.
- `PROXY_TOKEN` se inyecta en las compilaciones nativas con
  `--dart-define=PROXY_TOKEN=...` desde el GitHub Secret. No se commitea. La imagen web
  pública no lo lleva y pide el token una vez por navegador.
- La app exige HTTPS para el servidor salvo `localhost`/`127.0.0.1`; Apache redirige
  HTTP a HTTPS y añade HSTS.
- La UI de Ajustes oculta la clave local cuando el modo servidor está activo y ofrece
  Guardar/Probar/Desactivar.

## Seguridad

- HTTPS obligatorio en Apache; puertos Docker solo en loopback.
- Token largo y rotable; no es la clave de AEMET.
- La clave solo en `.env` del servidor (600), nunca en repo ni en dispositivos.
- El proxy no es un proxy abierto: allowlist de rutas y solo GET.
- Si se pierde un dispositivo, se rota el token; si se filtra la clave, se rota en
  AEMET.

## Verificación

- Tests de `AemetCliente` en modo servidor (token, sin clave local, reescritura de
  `datos`) y de `ConfiguracionController` (carga, URL por defecto, web relativa).
- Prueba local del proxy con la clave real: salud, 401 sin token, OpenData con dos
  pasos, XML y radar.
- Imagen Docker del proxy construida y probada con clave ficticia (health, 401,
  XML, radar, error de AEMET).
- El despliegue real en el VPS lo ejecuta el usuario con `deploy/VPS.md`.
