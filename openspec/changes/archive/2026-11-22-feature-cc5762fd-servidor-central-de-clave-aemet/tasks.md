# Tasks

## 1. Proxy

- [x] 1.1 `server/proxy.mjs` con rutas AEMET, inyección de clave y token
- [x] 1.2 Rate limit, timeout, CORS opcional y logs sin query strings
- [x] 1.3 `server/Dockerfile` y healthcheck
- [x] 1.4 Prueba local con clave real (OpenData, XML y radar)
- [x] 1.5 Prueba de la imagen Docker con clave ficticia y 401 de token

## 2. App

- [x] 2.1 `AemetCliente` con `baseUrlDatos`, token y `claveEnServidor`
- [x] 2.2 `ConfiguracionController` con URL/token, validación y prueba
- [x] 2.3 Ajustes con tarjeta de servidor y ocultación de la clave local
- [x] 2.4 Web relativa con modo servidor automático y mismo origen
- [x] 2.5 Previsión/estaciones con servidor y fallback XML
- [x] 2.6 Tests de cliente y configuración
- [x] 2.7 URL por defecto `https://meteo.jlizquierdo.com` en nativo y mismo origen en web
- [x] 2.8 Token inyectado desde el GitHub Secret en compilaciones nativas
- [x] 2.9 Validación HTTPS del servidor (salvo localhost) y HSTS en Apache

## 3. Despliegue

- [x] 3.1 `docker-compose.yml` (web + proxy en loopback)
- [x] 3.2 `deploy/apache-meteo.conf` con rutas `/aemet-*` antes de `/`
- [x] 3.3 `deploy/VPS.md` con DNS, TLS, pruebas y rotación
- [x] 3.4 `.env.example` y publicación de la imagen del proxy en release
- [x] 3.5 `docker-compose.proxy.yml` para usar el subdominio solo como proxy, sin web

## 4. Verificación

- [x] 4.1 `flutter analyze` y `flutter test` en verde
- [x] 4.2 Build Linux/web y proxy Docker correctos
- [x] 4.3 Documentación de la configuración en app y servidor
- [x] 4.4 Despliegue real en `meteo.jlizquierdo.com` y verificación de previsión/estación
