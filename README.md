# TolochaMeteo

[![CI](https://github.com/izquierdojl/tolochameteo/actions/workflows/ci.yml/badge.svg)](https://github.com/izquierdojl/tolochameteo/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/izquierdojl/tolochameteo)](https://github.com/izquierdojl/tolochameteo/releases)
[![Docker](https://img.shields.io/badge/docker-ghcr.io%2Fizquierdojl%2Ftolochameteo-blue)](https://github.com/izquierdojl/tolochameteo/pkgs/container/tolochameteo)

Aplicación **Flutter multiplataforma** para consultar la previsión y los datos
meteorológicos de **AEMET** de forma ágil y clara. Android es la plataforma principal;
también se compila para **iOS, Linux y Windows**, y se publica una **versión web en
Docker** para abrirla o instalarla fácilmente en cualquier equipo.

## Funciones

- **Favoritos** de municipios (previsión) y estaciones (datos observados).
- **Previsión municipal 7 días** con temperatura, sensación, viento, rachas,
  precipitación, probabilidad, nieve, cota de nieve, humedad, cielo y UV.
- **Previsión por horas (48 h)** con gráfico de temperatura y precipitación y tabla
  completa.
- **Estaciones**: observación de las últimas horas y climatología diaria de los
  últimos días; AEMET publica los datos validados con unos cuatro días de retraso y
  la app lo indica. Incluye un resumen provisional de los días recientes, separado de
  los datos validados.
- **Mapas**: radar de lluvia animado de RainViewer, composición de radares de AEMET
  sobre OpenStreetMap y acceso a los mapas oficiales de AEMET (radar, satélite,
  rayos y avisos).
- **Búsqueda** por nombre, provincia, comunidad autónoma y **cerca de mí** (GPS).
- **Ajustes**: clave de AEMET, tema sistema/claro/oscuro, fuentes y atribuciones.
- Tema **pine/ochre/moss** y tipografía Inter, como los demás proyectos Tolocha.

## Instalación

### Android

Descarga el APK de la última release:

<https://github.com/izquierdojl/tolochameteo/releases/latest/download/tolochameteo.apk>

Al estar fuera de Play Store, Android pedirá permitir la instalación desde el navegador
o el gestor de archivos.

> **Firma de release**: si no se han configurado los secretos `ANDROID_KEYSTORE_*`, el
> APK se firma con la clave de depuración para que pueda probarse. Para producción, crea
> un keystore y añade `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
> `ANDROID_KEY_ALIAS` y `ANDROID_KEY_PASSWORD` en GitHub → Settings → Secrets. No
> commitees nunca el keystore.

### Linux y Windows

- Linux:
  - `tolochameteo-amd64.deb` (Debian/Ubuntu): `sudo apt install ./tolochameteo-amd64.deb`.
  - `tolochameteo-x86_64.rpm` (Fedora/openSUSE): `sudo dnf install ./tolochameteo-x86_64.rpm`.
  - `tolochameteo-x86_64.flatpak`: `flatpak install --user ./tolochameteo-x86_64.flatpak`.
  - `tolochameteo-linux-x86_64.tar.gz` (portátil).
- Windows:
  - `tolochameteo-windows-x64.msi` (instalador): `msiexec /i tolochameteo-windows-x64.msi`.
  - `tolochameteo-windows-x64.zip` (portátil).

Todos los paquetes se publican en la última release con su checksum SHA-256.

### iOS

Se publica `tolochameteo-ios-unsigned.zip` (build sin firmar) hasta que se decida usar
una cuenta de desarrollador Apple. Para instalarlo en un dispositivo hay que firmarlo
con Xcode y un perfil propio.

### Docker (versión web)

```bash
docker run --rm -p 8080:80 ghcr.io/izquierdojl/tolochameteo:latest
```

Abre <http://localhost:8080>. La imagen sirve la app web con nginx e incluye un proxy
de solo lectura hacia AEMET para evitar las restricciones CORS del navegador; no hay
backend de datos, cuentas ni telemetría. También puede construirse en local:

```bash
docker build -t tolochameteo:local .
docker run --rm -p 8080:80 tolochameteo:local
```

## Clave de AEMET

La **previsión** funciona sin clave usando el XML público de AEMET. Para las
**estaciones**, la observación y la climatología se necesita una clave gratuita de
AEMET OpenData:

1. Solicítala en <https://opendata.aemet.es/centrodedescargas/altaUsuario>.
2. Pégala en **Ajustes → AEMET OpenData** y pulsa «Probar».
3. Se guarda solo en el dispositivo.

## Servidor central de clave AEMET (opcional)

Si la app es para ti y tu familia, puedes dejar la clave de AEMET en un VPS y no
tener que repetirla en cada dispositivo:

- El servidor incluye un **proxy de solo lectura** (`server/proxy.mjs`) que añade
  la clave de AEMET y exige un token familiar.
- Las compilaciones nativas privadas llevan la URL `https://meteo.jlizquierdo.com` y
  el token del proxy embebidos desde el GitHub Secret `PROXY_TOKEN`; no hay que
  configurar nada. La web pide el token una vez por navegador.
- El token solo da acceso al proxy (no es la clave de AEMET) y se puede extraer de un
  APK; por eso las compilaciones son privadas y el token se puede rotar.
- Todo el tráfico público va por HTTPS; los contenedores solo escuchan en loopback.
- La previsión sigue teniendo el XML público como alternativa; las estaciones
  necesitan el servidor o una clave local.

Despliegue completo: [`deploy/VPS.md`](deploy/VPS.md). El `docker-compose.yml`
levanta la web y el proxy en `127.0.0.1:8080` y `127.0.0.1:8081`; si solo quieres
el proxy (sin web), usa `docker-compose.proxy.yml` con el puerto reservado
`127.0.0.1:22304`.

En la app: **Ajustes → Servidor central** permite comprobar la URL y el token. En
las releases nativas ya vienen configurados; la web pide el token una vez.

Si compilas manualmente para la familia:

```bash
flutter build apk --release \
  --dart-define=AEMET_SERVER_URL=https://meteo.jlizquierdo.com \
  --dart-define=PROXY_TOKEN="$(cat ~/keystores/tolochameteo/proxy_token.txt)"
```

No commitees el token: en CI se inyecta desde el secreto `PROXY_TOKEN`.

## Datos y atribución

- Previsión y observación: **AEMET** (OpenData y XML público). © AEMET. Autorizado el
  uso de la información y su reproducción citando a AEMET como autora de la misma.
- Radar global: **RainViewer** (<https://www.rainviewer.com/>).
- Mapa base: **© OpenStreetMap contributors** (ODbL).
- Catálogo de municipios: INE/IGN, a partir de `spanish-cities-info`.
- Catálogo de estaciones: inventario de AEMET OpenData (instantánea versionada).

Los mapas y la previsión necesitan conexión. La app avisa de ello y mantiene el resto de
funciones operativas.

## Privacidad

Sin cuentas, sin telemetría y sin servidores propios. La clave de AEMET, los favoritos y
el tema se guardan en el dispositivo. La ubicación se solicita solo al pulsar «Cerca de
mí» y no se almacena.

## Desarrollo

Requisitos: Flutter 3.50.1 (stable), Dart 3.14, Node 24 y, para Android, JDK 21 + Android
SDK.

```bash
flutter pub get
npm run verify          # OpenSpec + formato + analyze + tests
flutter run -d linux    # o android, windows, chrome…
flutter build apk --release
flutter build linux --release
flutter build web --release
```

El build Linux de Flutter usa `clang++`. Si no está instalado, puede usarse el clang del
NDK de Android:

```bash
export PATH=~/Android/Sdk/ndk/<versión>/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
flutter build linux --release
```

### Estructura

```
lib/app            arranque, tema y shell de navegación
lib/core           API AEMET, catálogos, modelos, repositorios, servicios y widgets
lib/features       favoritos, inicio, previsión, estaciones, explorar, mapas y ajustes
assets/data        catálogos locales de municipios y estaciones
openspec           cambios y especificaciones (spec-driven)
scripts            gobernanza, cambios, versión y verificación
```

### OpenSpec

Toda funcionalidad empieza como change en `openspec/changes/`:

```bash
scripts/new_change.sh feature "Mi nueva capacidad" dev
```

La constitución completa y el flujo de trabajo están en [`AGENTS.md`](AGENTS.md) y
[`openspec/config.yaml`](openspec/config.yaml). Los skills se regeneran con
`openspec update`, pero la configuración personalizada está protegida por
`scripts/check_openspec_config.sh`.

### CI/CD

- `ci.yml`: gobernanza, formato, análisis, tests y commitlint; builds de comprobación en
  `dev` y solo calidad en los PRs a `main`.
- `prepare-release.yml` (manual, sobre `dev`): espera CI verde, calcula el bump semver y
  crea el commit de versión sin tag.
- `release.yml` (al fusionar en `main`): crea el tag `vX.Y.Z` en `main`, publica APK,
  iOS sin firmar, Linux, Windows, imagen web y proxy en GHCR, y sincroniza `main` en
  `dev`.
