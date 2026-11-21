# Despliegue en el VPS: meteo.jlizquierdo.com

Arquitectura:

```
Internet
  │ HTTPS (Apache)
  ▼
meteo.jlizquierdo.com
  ├── /                 → web (contenedor nginx)
  └── /aemet-api/       → proxy (añade la clave de AEMET)
      /aemet-sh/        → proxy
      /aemet-xml/       → proxy
      /aemet-eltiempo/  → proxy
```

La clave de AEMET vive solo en el `.env` del VPS. Los dispositivos guardan la URL
y el token familiar, nunca la clave.

## 1. DNS y puertos

- Crea el registro DNS `meteo.jlizquierdo.com` apuntando al VPS (A/AAAA).
- Abre los puertos 80 y 443 en el cortafuegos.

## 2. Desplegar los contenedores

El repositorio es **privado**. Clónalo con tu clave SSH o con un token de acceso:

```bash
sudo mkdir -p /opt/tolochameteo
sudo git clone git@github.com:izquierdojl/tolochameteo.git /opt/tolochameteo
# o: sudo git clone https://<TOKEN>@github.com/izquierdojl/tolochameteo.git /opt/tolochameteo
cd /opt/tolochameteo

cp .env.example .env
chmod 600 .env
nano .env
```

Rellena:

```dotenv
AEMET_API_KEY=eyJ...tu_clave_real...
PROXY_TOKEN=<resultado de: openssl rand -hex 32>
ALLOWED_ORIGIN=https://meteo.jlizquierdo.com
MAX_REQUESTS_PER_MINUTE=120
```

Guarda el token en tu gestor de contraseñas: lo necesitarán los móviles y la web.

Si las imágenes de GHCR son privadas, autentica Docker con un token que tenga
`read:packages`:

```bash
echo "<TU_TOKEN_CON_READ_PACKAGES>" | docker login ghcr.io -u izquierdojl --password-stdin
```

```bash
# Si la imagen del proxy ya está publicada:
docker compose pull
docker compose up -d

# Si aún no está publicada, constrúyela en el VPS:
docker build -t ghcr.io/izquierdojl/tolochameteo-proxy:latest ./server
docker compose up -d

docker compose ps
curl http://127.0.0.1:8081/healthz
```

Los puertos 8080 (web) y 8081 (proxy) solo escuchan en `127.0.0.1`; Apache es el
único punto de entrada público.

## 3. Apache y HTTPS

```bash
sudo a2enmod proxy proxy_http ssl headers rewrite
sudo cp deploy/apache-meteo.conf /etc/apache2/sites-available/meteo.conf
sudo a2ensite meteo
sudo apachectl configtest
sudo systemctl reload apache2
sudo certbot --apache -d meteo.jlizquierdo.com
```

El archivo de ejemplo ya apunta a los certificados de Let's Encrypt. Si certbot
modifica el VirtualHost, revisa que las reglas `ProxyPass /aemet-*` sigan **antes**
de `ProxyPass /` y que `mod_proxy` y `mod_headers` estén activos.

## 4. Comprobaciones

```bash
# XML público (sin token)
curl -sS https://meteo.jlizquierdo.com/aemet-xml/municipios/localidad_28079.xml | head -c 80

# Sin token debe devolver 401
curl -sS -o /dev/null -w "%{http_code}\n" \
  https://meteo.jlizquierdo.com/aemet-api/prediccion/especifica/municipio/diaria/28079

# Con token debe devolver el sobre de AEMET con estado 200
TOKEN="$(grep '^PROXY_TOKEN=' /opt/tolochameteo/.env | cut -d= -f2-)"
curl -sS -H "X-Tolocha-Token: $TOKEN" \
  https://meteo.jlizquierdo.com/aemet-api/prediccion/especifica/municipio/diaria/28079 \
  | python3 -m json.tool | head -20

# La web
curl -sS https://meteo.jlizquierdo.com/ | grep -o '<title>[^<]*</title>'
```

## 5. Configurar la app

- Android/iOS/Linux/Windows: **Ajustes → Servidor central**. La URL por defecto ya es
  `https://meteo.jlizquierdo.com`; pega el `PROXY_TOKEN` y pulsa **Probar servidor**.
  Deja vacía la clave local de AEMET: en modo servidor no se usa.
- Web: abre `https://meteo.jlizquierdo.com`, entra en Ajustes y pega el token. El
  modo servidor se activa solo porque la web usa el mismo origen.
- Si compilas un APK para la familia, puedes dejar la URL puesta:
  ```bash
  flutter build apk --release \
    --dart-define=AEMET_SERVER_URL=https://meteo.jlizquierdo.com
  ```
  El token se pega una vez en cada dispositivo; no se mete en el binario.

## 6. Seguridad y mantenimiento

- No commitees `.env` ni la clave. El `.gitignore` ya lo excluye.
- El proxy no registra la clave ni las query strings; solo método, ruta y estado.
- `PROXY_TOKEN` debe ser largo y aleatorio. Si un dispositivo se pierde, cámbialo:
  ```bash
  openssl rand -hex 32
  nano .env
  docker compose up -d proxy
  ```
  y actualiza el token en los dispositivos.
- Si cambias la clave de AEMET, actualiza `.env` y reinicia el proxy.
- Si el proxy cae, la previsión puede seguir por XML público; las estaciones no.
- El proxy solo permite GET a rutas de AEMET. No es un proxy abierto.

## Problemas frecuentes

| Síntoma | Causa probable |
|---|---|
| 502 en `/aemet-*` | El contenedor `proxy` no está levantado o AEMET no responde. |
| 401 `{"error":"token"}` | El token de la app no coincide con `PROXY_TOKEN`. |
| 401 con `estado` de AEMET | La `AEMET_API_KEY` no es válida o ha caducado. |
| La web carga pero las estaciones fallan | Falta el token en Ajustes o Apache no enruta `/aemet-api/`. |
| El mapa AEMET no carga | Apache debe enrutar `/aemet-eltiempo/` al proxy. |
