# Proposal

## Why

La app es privada, para el usuario y su familia. Mantener la clave de AEMET en cada
dispositivo es incómodo y multiplica el riesgo de filtrarla. Un servidor propio permite
centralizarla y que los dispositivos solo guarden una URL y un token familiar.

## What Changes

- Proxy de solo lectura en `server/proxy.mjs` (Node 24, sin dependencias):
  - añade `AEMET_API_KEY` desde el entorno a `/aemet-api/*`;
  - reenvía `/aemet-sh/*`, `/aemet-xml/*` y `/aemet-eltiempo/*`;
  - exige `X-Tolocha-Token` en `/aemet-api` y `/aemet-sh`;
  - limita peticiones, no registra la clave ni las query strings y solo permite GET.
- `server/Dockerfile`, `docker-compose.yml` (web + proxy en `127.0.0.1`) y
  `deploy/apache-meteo.conf` para `meteo.jlizquierdo.com`.
- Guía de despliegue `deploy/VPS.md` con DNS, TLS, Apache, pruebas y rotación.
- Modo servidor en la app: Ajustes guarda URL y token familiar, aplica las bases
  `/aemet-api` y `/aemet-sh`, envía el token y deja de usar la clave local. La URL
  por defecto es `https://meteo.jlizquierdo.com`.
- Las compilaciones nativas privadas inyectan `PROXY_TOKEN` desde un GitHub Secret en
  tiempo de compilación (no en el código); la web pública pide el token una vez.
- La app exige HTTPS para el servidor salvo localhost; Apache redirige a HTTPS y envía
  HSTS; los contenedores solo escuchan en loopback.
- La web con bases relativas activa el modo servidor automáticamente (mismo origen).
- La previsión mantiene el XML público como alternativa si el servidor no responde.
- Publicación de la imagen `ghcr.io/izquierdojl/tolochameteo-proxy` en el release.

## Capabilities

### New Capabilities

- `servidor-central`: proxy privado de AEMET con token familiar y modo servidor en la
  app para no guardar la clave en cada dispositivo.

### Modified Capabilities

- `favoritos-configuracion`: Ajustes incorpora URL, token y prueba del servidor.
- `prevision-municipal`: la fuente OpenData puede ir a través del servidor.
- `observacion-estaciones`: las estaciones usan el servidor o la clave local.

## Impact

- `server/`, `deploy/VPS.md`, `deploy/apache-meteo.conf`, `docker-compose.yml`,
  `.env.example`.
- `AemetCliente`, `ConfiguracionController`, `ConfiguracionPantalla`, `main.dart`.
- `release.yml` publica la imagen del proxy; CI añade tests de configuración.
- El VPS necesita Docker, Apache, DNS y certificado TLS.

## Fuera de alcance

- Cuentas de usuario, tokens por persona o panel de administración.
- Devolver la clave de AEMET a los dispositivos.
- Despliegue automático en el VPS desde GitHub Actions.
- Publicación en tiendas.
