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
      /aemet-avisos/    → proxy (feed CAP público, sin clave)
```

La clave de AEMET vive solo en el `.env` del VPS. Las compilaciones nativas privadas
llevan el token familiar embebido desde GitHub Secrets; la web lo pide una vez. Ningún
dispositivo guarda la clave de AEMET. Todo el tráfico público va por HTTPS.

## 1. DNS y puertos

- Crea el registro DNS `meteo.jlizquierdo.com` apuntando al VPS (A/AAAA).
- Abre los puertos 80 y 443 en el cortafuegos.

## 2. Desplegar los contenedores

### Variante solo proxy (sin web)

Si el subdominio solo se usa para que la app obtenga la clave de AEMET, no
despliegues el contenedor web. Usa `docker-compose.proxy.yml`:

```bash
cd /opt/tolochameteo
cp .env.example .env
chmod 600 .env
nano .env

docker compose -f docker-compose.proxy.yml up -d
docker compose -f docker-compose.proxy.yml ps
curl http://127.0.0.1:22304/healthz
```

Apache debe enviar todo a `127.0.0.1:22304`:

```apache
ProxyPreserveHost On
ProxyPass        / http://127.0.0.1:22304/
ProxyPassReverse / http://127.0.0.1:22304/
```

La raíz `/` devolverá 404: es normal, solo existen `/aemet-*` y `/healthz`.
La app usa `https://meteo.jlizquierdo.com` (443) y Apache reenvía a 22304.

### Variante web + proxy

Si además quieres servir la app web, usa el `docker-compose.yml` completo y
enruta `/` a la web y `/aemet-*` al proxy (ver más abajo).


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

Rellena el `.env` con la clave de AEMET y el **mismo token** que ya está configurado
en el GitHub Secret `PROXY_TOKEN` (el que llevan las apps nativas):

```dotenv
AEMET_API_KEY=eyJ...tu_clave_real...
PROXY_TOKEN=<token_de_~/keystores/tolochameteo/proxy_token.txt>
ALLOWED_ORIGIN=https://meteo.jlizquierdo.com
MAX_REQUESTS_PER_MINUTE=120
```

### Cómo obtener el token

En tu máquina de desarrollo está en:

```bash
cat ~/keystores/tolochameteo/proxy_token.txt
```

También hay una plantilla con el token y un hueco para la clave de AEMET:

```bash
cat ~/keystores/tolochameteo/vps.env
```

Puedes copiarla al VPS y editar solo `AEMET_API_KEY`:

```bash
scp ~/keystores/tolochameteo/vps.env usuario@tu-vps:/tmp/vps.env
ssh usuario@tu-vps
sudo mv /tmp/vps.env /opt/tolochameteo/.env
sudo chmod 600 /opt/tolochameteo/.env
sudo nano /opt/tolochameteo/.env
```

No generes otro token si quieres que los APK ya publicados funcionen: el token del
`.env` debe coincidir con el GitHub Secret `PROXY_TOKEN`. Si lo cambias, actualiza el
secret, vuelve a publicar la app o escribe el nuevo token manualmente en Ajustes.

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

# Avisos CAP públicos (sin token)
curl -sS https://meteo.jlizquierdo.com/aemet-avisos/rss/CAP_AFAE_ATOM.xml | head -c 80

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

- Android/iOS/Linux/Windows: las releases nativas privadas ya llevan la URL
  `https://meteo.jlizquierdo.com` y el token del proxy, inyectado desde el GitHub
  Secret `PROXY_TOKEN`. No hay que configurar nada; en **Ajustes → Servidor central**
  se puede comprobar que está activo.
- Web: abre `https://meteo.jlizquierdo.com`, entra en Ajustes y pega el token una vez
  por navegador. El modo servidor se activa solo porque la web usa el mismo origen.
- Si compilas un APK manualmente y quieres que ya salga configurado:
  ```bash
  flutter build apk --release \
    --dart-define=AEMET_SERVER_URL=https://meteo.jlizquierdo.com \
    --dart-define=PROXY_TOKEN="$(cat ~/keystores/tolochameteo/proxy_token.txt)"
  ```
  No commitees el token: pásalo solo por `--dart-define` o desde el secret de CI.

## 6. Seguridad y mantenimiento

- No commitees `.env` ni la clave. El `.gitignore` ya lo excluye.
- El proxy no registra la clave ni las query strings; solo método, ruta y estado.
- Apache redirige HTTP a HTTPS y envía HSTS; los contenedores solo escuchan en
  `127.0.0.1`. La app rechaza URLs `http://` salvo localhost para pruebas.
- El token queda embebido en los APK/binarios nativos privados: cualquiera que tenga
  el binario puede extraerlo. Es un token de acceso al proxy, no la clave de AEMET;
  si se filtra, rótalo y actualiza el secret y las apps.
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

## Tailscale + AdGuard Home

Si Tailscale usa AdGuard Home como DNS y cambias la IP del VPS, los clientes pueden
seguir recibiendo la IP antigua por caché. Síntomas: `dig @100.100.100.100 meteo...`
devuelve la IP vieja, pero `dig @1.1.1.1 meteo...` devuelve la nueva.

Solución recomendada:

1. En AdGuard Home: **Filters → DNS rewrites → Add DNS rewrite**
   - Dominio: `meteo.jlizquierdo.com`
   - Respuesta: `212.227.87.172` (la IP actual del VPS)
   - Tipo: `A`
2. Limpia la caché de AdGuard: **Settings → DNS settings → Clear cache**, o reinicia
   el contenedor/servicio.
3. Reconecta Tailscale y reinicia el móvil si Android conserva la respuesta antigua.
4. Comprueba:

   ```bash
   dig @192.168.18.2 meteo.jlizquierdo.com A
   dig @100.100.100.100 meteo.jlizquierdo.com A
   ```

   Ambas deben devolver la IP del VPS.

Si Tailscale no consulta AdGuard para ese dominio, añade un **Split DNS** en la consola
de Tailscale para `meteo.jlizquierdo.com` apuntando a `1.1.1.1` o `8.8.8.8`.

## Problemas frecuentes

| Síntoma | Causa probable |
|---|---|
| 502 en `/aemet-*` | El contenedor `proxy` no está levantado o AEMET no responde. |
| 401 `{"error":"token"}` | El token de la app no coincide con `PROXY_TOKEN`. |
| 401 con `estado` de AEMET | La `AEMET_API_KEY` no es válida o ha caducado. |
| La web carga pero las estaciones fallan | Falta el token en Ajustes o Apache no enruta `/aemet-api/`. |
| El mapa AEMET no carga | Apache debe enrutar `/aemet-eltiempo/` al proxy. |
