# AGENTS.md — TolochaMeteo

Constitución del proyecto. Estas reglas gobiernan todo el desarrollo de este repositorio
y **prevalecen sobre costumbres externas**. Si una instrucción puntual contradice este
documento, se detiene y se consulta al usuario.

## 1. Proyecto

TolochaMeteo es una aplicación **Flutter multiplataforma** para consultar la previsión y
los datos meteorológicos de la Agencia Estatal de Meteorología (AEMET) de forma ágil y
clara. Plataformas: **Android (principal), iOS, Linux y Windows**. Además se publica una
versión **web en una imagen Docker** para poder abrirla o instalarla fácilmente en
cualquier equipo o servidor.

Funcionalidad de referencia:

- **Favoritos** de municipios (para previsión) y de estaciones meteorológicas (para
  observación).
- **Previsión municipal**: 7 días completos y próximas 48 horas, con temperatura,
  sensación térmica, viento, rachas, precipitación, probabilidad de precipitación,
  nieve, humedad, cota de nieve, estado del cielo y UV.
- **Datos de estaciones**: observación de las últimas horas y climatología diaria de los
  últimos días (temperatura, viento, precipitación, humedad, etc.).
- **Mapas**: radar de lluvia animado sobre OpenStreetMap, composición de radares de
  AEMET y acceso a los mapas oficiales (radar, satélite, rayos, avisos).
- **Búsqueda** de municipios y estaciones por nombre, provincia, comunidad autónoma y
  **cerca de mí** (ubicación del dispositivo).

- Idioma de UI, documentación, commits y conversación: **español**.
- Referencia de estilo, estructura y lecciones aprendidas: `izquierdojl/tolochatracks`
  (paleta pine/ochre/moss, tipografía Inter, tema claro y oscuro siguiendo el sistema).
- Versión inicial en `0.x` hasta que la app sea usable; `1.0.0` lo decide el usuario.

## 2. Stack tecnológico

| Capa | Decisión |
|---|---|
| Framework | Flutter estable (versión fijada en `.fvmrc`, que usan la CI y Docker). |
| Lenguaje | Dart estricto con `flutter_lints`; `dart format` como formateador. |
| Plataformas | Android, iOS, Linux, Windows y web (la web alimenta la imagen Docker). |
| Estado | `provider` (suficiente para el alcance; sin gestores complejos). |
| Red | `http`; clientes AEMET OpenData, XML público y feed CAP inyectables para tests; API pública de GitHub para la última release. |
| Avisos | Feed público Atom y XML CAP 1.2 de AEMET; `archive` para el `tar.gz` del estado completo; sin clave. |
| Notificaciones | `flutter_local_notifications` para avisos locales y `workmanager` para la comprobación en segundo plano en Android/iOS; sin push ni cuentas. |
| Persistencia | `shared_preferences`: clave de AEMET, tema y favoritos. Catálogos locales de municipios y estaciones en `assets/data/`. |
| Ubicación | `geolocator`, solo cuando el usuario pulsa «Cerca de mí»; sin ubicación en segundo plano. |
| Mapas | `flutter_map` + `latlong2`; teselas de OpenStreetMap, radar global de RainViewer y composición de AEMET. |
| Gráficos | `fl_chart` para temperatura y precipitación. |
| Fechas y números | `intl` en español. |
| UI | `material_ui` (Material de Flutter 3.50) + `cupertino_ui`; `flutter_svg` para la marca. |
| Enlaces y versión | `url_launcher` y `package_info_plus`. |
| Actualizaciones | GitHub Releases; `crypto` (SHA-256) y `path_provider` (caché) para la descarga en Android; instalador del sistema por canal nativo. |
| Calidad | `flutter analyze` + `flutter test` + `dart format`; tests de parsers, cliente AEMET, catálogo y estados clave. |
| Servidor central | `server/proxy.mjs` (Node 24, sin dependencias) con `AEMET_API_KEY` y `PROXY_TOKEN`; Docker Compose y Apache. |
| Distribución | GitHub Releases (APK, iOS sin firmar, Linux y Windows) e imágenes web y proxy en GHCR. |

Stack cerrado: **no se cambia de framework, librerías base ni gestor de paquetes** sin
decisión explícita del usuario y actualización de este documento.

## 3. Arquitectura

- **Estructura**: `lib/app` (arranque, tema, shell) · `lib/core` (`api`, `catalogos`,
  `models`, `repositorios`, `servicios`, `utilidades`, `widgets`) ·
  `lib/features/<feature>/` (`data/` + `ui/`). El proxy central vive en `server/` y
  el despliegue en `deploy/` (`VPS.md`, `apache-meteo.conf`).
- **Sin lógica de negocio en widgets**: las pantallas llaman a controladores,
  repositorios o servicios; los parsers y cálculos son funciones puras y testeables.
- **Tema centralizado** en `lib/app/theme` con la paleta pine/ochre/moss y una extensión
  `ColoresMeteo`; nunca colores literales en widgets.
- Modelos inmutables con parseo tolerante: AEMET mezcla UTF-8 e ISO-8859-1/15 y puede
  omitir campos; una respuesta rara no debe tumbar la app.
- Los servicios de plataforma (ubicación, clientes HTTP) se inyectan para poder testear
  sin plugins ni red.
- **Mapas opcionales**: la previsión, los favoritos y las estaciones deben funcionar sin
  radar y sin teselas; la app avisa de que los mapas requieren conexión.

## 4. Datos, fuentes y privacidad

- **Previsión**: AEMET OpenData (API oficial) cuando hay clave; si no, XML público de
  AEMET para que la app sea útil desde el primer arranque. La fuente usada se muestra en
  la UI.
- **Observación y climatología**: AEMET OpenData; requieren la clave gratuita. Sin clave
  se explica cómo obtenerla y qué se puede hacer sin ella.
- **Resumen diario provisional**: se obtiene del endpoint público de la web de AEMET
  (`/es/api-eltiempo/udat/tablas-graficas/diario/...`), sin clave. La app lo muestra
  separado y etiquetado como provisional; no sustituye a la climatología validada y en
  web se sirve por la ruta `/aemet-eltiempo` del proxy.
- **Catálogos locales**: municipios del INE/IGN (dataset `spanish-cities-info`, con
  coordenadas) y estaciones del inventario de AEMET (instantánea versionada). Permiten
  buscar por nombre, provincia, comunidad y cercanía sin depender de la API.
- **Mapas**: OpenStreetMap (ODbL), RainViewer (radar global, uso personal/educativo con
  atribución) y composición de radares de AEMET. Atribución visible en el mapa y en
  Acerca de.
- **Avisos oficiales**: feed público Atom de AEMET y XML CAP 1.2, sin clave. La app
  descarga el estado completo en `tar.gz`, filtra en el dispositivo por los polígonos de
  las zonas y la proximidad a los favoritos, y muestra el nivel, la vigencia y la
  instrucción. La web usa la ruta pública `/aemet-avisos` del proxy; los favoritos no
  salen del dispositivo.
- **Servidor central (opcional)**: la clave de AEMET puede vivir en un VPS propio y
  el dispositivo solo guardar la URL y un token familiar. La URL por defecto es
  `https://meteo.jlizquierdo.com`; la web usa el mismo origen. El repositorio
  y sus releases son públicos: ningún binario publicado lleva el token
  (`scripts/check_sin_token.sh` lo comprueba en CI) y cada dispositivo lo guarda una vez
  en Ajustes. Sin token, las apps nativas no llaman al proxy y usan la clave propia o el
  XML público. El proxy es de solo lectura, exige
  el token en `/aemet-api` y `/aemet-sh`, no registra la clave ni las query strings y
  limita las peticiones. Todo el tráfico público va por HTTPS.
- **Notificaciones**: locales, generadas en el dispositivo a partir del feed CAP. No hay
  push, FCM, APNs, cuentas ni telemetría. Android comprueba en segundo plano con
  WorkManager; iOS lo hace best effort. Linux/Windows y web solo notifican cuando la app
  comprueba, y la web necesita permiso explícito.
- **Actualizaciones**: Android, Linux y Windows consultan la última release en la API
  pública de GitHub al abrir la app, como mucho una vez cada 24 horas y si no se ha
  desactivado en Ajustes, o a mano desde Acerca de. No se envían datos de la persona ni se
  consulta con la app cerrada. Android descarga el APK solo si el usuario lo pide y lo
  instala tras verificar su SHA-256; Linux y Windows abren la página de la release.
- **Privacidad**: no hay cuentas ni telemetría. La clave de AEMET (local o en el
  servidor), los favoritos y la ubicación no se envían a terceros. La ubicación se pide
  solo al pulsar «Cerca de mí» y no se guarda.
- Atribución obligatoria: «© AEMET. Autorizado el uso de la información y su reproducción
  citando a AEMET como autora de la misma», «© OpenStreetMap contributors» y RainViewer.

## 5. Plataformas y permisos

- **Android**: `INTERNET`, `POST_NOTIFICATIONS`, `ACCESS_COARSE_LOCATION`,
  `ACCESS_FINE_LOCATION` y `REQUEST_INSTALL_PACKAGES` (solo para abrir el instalador del
  sistema al actualizar). No se pide ubicación en segundo plano ni servicios en primer
  plano. `minSdk` el de Flutter; WorkManager comprueba avisos cada unos 30 minutos.
- **iOS**: `NSLocationWhenInUseUsageDescription` en español, permiso de notificaciones y
  `UIBackgroundModes`/`BGTaskScheduler` para la comprobación best effort. La app no usa
  ubicación en segundo plano. El release de iOS se publica **sin firmar** hasta que el
  usuario decida usar una cuenta de desarrollador Apple.
- **Linux/Windows**: la ubicación puede no estar disponible; la búsqueda por cercanía
  muestra un mensaje claro y el resto de la app sigue funcionando.
- **Web/Docker**: la geolocalización depende del navegador y de HTTPS; el resto funciona
  igual. La imagen se sirve con nginx y cabeceras de seguridad básicas.

## 6. Reglas de código

- Dart estricto; errores de análisis = tarea no terminada.
- Commits **convencionales** en español (`feat:`, `fix:`, `docs:`, `infra:`, `refactor:`,
  `test:`, `chore:`; `BREAKING CHANGE` o `!` para major). Commitlint en CI.
- Antes de dar una tarea por terminada: `flutter analyze && flutter test` en verde (y
  `dart format` aplicado). El comando único es `npm run verify`.
- **Nunca** se commitean secretos: keystores, claves de AEMET y tokens viven en GitHub
  Secrets o fuera del repo; existe `.gitignore` para artefactos de build.
- Textos de UI, documentación y mensajes de error para el usuario: español.
- Sin comentarios en el código salvo que se pidan explícitamente.
- Las cantidades se guardan en unidades del SI cuando aplica y se formatean en la capa de
  UI (km/h, mm, °C, m).

## 7. Flujo de trabajo OpenSpec

- Toda funcionalidad empieza como change en `openspec/changes/` creado con
  `scripts/new_change.sh <tipo> "<título>" [rama]`. El flujo de `/opsx-propose` lo hace
  él mismo: pregunta tipo, título y rama si faltan (al inicio o tras explorar) y ejecuta
  el script; no hace falta correrlo antes de proponer.
- **Tipos** (clasificación del change): `feature | bug | docs | infra | refactor | test | chore`.
- **Nombre del change**: `<tipo>-<id8>-<slug>`, p. ej. `feature-a3f9c21b-alta-favoritos`.
  El `id8` son 8 hex únicos estilo git, generados por `scripts/spec_id.py`.
- **Metadata obligatoria** en `meta.yaml` dentro del change: `tipo`, `id`, `titulo`,
  `autor` (git user), `fecha` (ISO 8601 con zona horaria), `branch`. La valida
  `scripts/check_changes.sh` (se ejecuta en CI).
- **Ramas**: `main` = producción; `dev` = integración y **destino de todos los PR**.
  Cada change declara `branch: dev` (trabajo directo sobre `dev`) o `branch: feature`
  (rama `feature/<tipo>-<id8>-<slug>` con PR a `dev`). El usuario lo define por change;
  el defecto es `dev` y se configura en `scripts/new_change.sh` (`DEFAULT_BRANCH`).
  Cada fusión en `dev` dispara versión y release (§8).
- Archivar un change = commitear TODO (código + specs) en la rama de trabajo antes del
  merge. Verificar con `git status` que no queda nada sin commitear.
- **Sincronizar `todowrite` con el plan**: el panel lateral "Todo" solo refleja la
  herramienta `todowrite` y no se actualiza solo. Al aplicar un change, inicializar
  `todowrite` con las tareas del `tasks.md` y actualizarla tras completar cada tarea
  (mismo estado que el checkbox `- [ ]` → `- [x]`; la tarea en curso como
  `in_progress`). Nunca dejar la lista en el estado de llamadas anteriores.
- Los cambios pequeños se archivan pronto: un change = una capacidad.

## 8. Versionado y releases

- Formato semver `X.Y.Z` (+ número de build `+N` en `pubspec.yaml`). La versión se
  prepara **a mano desde `dev`** con `prepare-release.yml` (`workflow_dispatch`):
  espera la CI verde, analiza los commits desde el último tag y ejecuta
  `node scripts/bump.js <bump> --no-tag` (sincroniza `pubspec.yaml` + `package.json` y
  crea el commit `chore(release): vX.Y.Z`), que se empuja a `dev` **sin tag**.
  - `feat` o tipo `feature` → **minor**; `fix`/`bug` → **patch**;
    `BREAKING CHANGE`/`!` → **major**.
  - `infra`/`docs`/`refactor`/`test`/`chore` → **patch** salvo `BREAKING`.
- Al fusionar `dev → main`, `release.yml` lee la versión, crea el tag `vX.Y.Z` sobre el
  commit de `main` (o reutiliza el existente si ya está en ese mismo commit) y publica:
  - **APK** Android (firmado si están los secretos; si no, APK de comprobación).
  - **iOS** sin firmar (`flutter build ios --release --no-codesign`).
  - **Linux** `tar.gz` y **Windows** `zip`.
  - **Imagen Docker web** en `ghcr.io/izquierdojl/tolochameteo` con etiquetas `latest`,
    `vX.Y.Z` y el SHA del commit.
  - **Imagen del proxy** en `ghcr.io/izquierdojl/tolochameteo-proxy` con las mismas
    etiquetas.
  - Después sincroniza `main` en `dev` con un merge; si hay conflicto, el job falla y se
    resuelve a mano antes de preparar otra release.
- Los assets usan nombres estables para permitir enlaces de descarga directa:
  `https://github.com/izquierdojl/tolochameteo/releases/latest/download/tolochameteo.apk`,
  `tolochameteo-ios-unsigned.zip`, `tolochameteo-linux-x86_64.tar.gz`,
  `tolochameteo-amd64.deb`, `tolochameteo-x86_64.rpm`,
  `tolochameteo-x86_64.flatpak`, `tolochameteo-windows-x64.zip` y
  `tolochameteo-windows-x64.msi`.
- `main` es la rama de producción; `dev` es integración y destino de los PR. Los scripts
  manuales `npm run release:major|minor|patch` siguen disponibles para emergencias y
  crean commit + tag.
- Los skills de OpenSpec se regeneran con `openspec update`: **las reglas de release y la
  configuración personalizada viven aquí y en `openspec/config.yaml`**, y se re-aplican
  si un update las altera. `scripts/check_openspec_config.sh` falla en CI si se pierde la
  configuración personalizada (marcador `tolochameteo:config-personalizada`).

## 9. CI/CD y distribución

- `ci.yml`: `check_changes.sh` + `check_openspec_config.sh` + `dart format` +
  `flutter analyze` + `flutter test` + commitlint en PRs, y builds de comprobación
  (APK, web y Linux). Corre en PRs a `dev`/`main` y en push a `dev`; en PRs a `main` solo
  se ejecuta la calidad, sin builds.
- `prepare-release.yml` (manual, sobre `dev`) → comprueba que la CI de la punta de `dev`
  está en verde → analiza commits desde el último tag → bump + commit sin tag + push a
  `dev`. No publica.
- `release.yml` (push a `main` y manual) → prepara el tag `vX.Y.Z` en `main`, construye y
  publica los artefactos, y sincroniza `main` en `dev`. Sin tag no hay release.
- `release.yml`: jobs Android, iOS (macOS, sin firma), Linux (`tar.gz`, `.deb`, `.rpm`),
  Windows (`zip`, `.msi`), Flatpak (GNOME 49), Docker (web) y publicador de GitHub
  Releases. Los binarios de escritorio se empaquetan con nombres estables y checksums
  SHA-256.
- **Docker**: `Dockerfile` multi-stage (Flutter web + nginx) e imagen del proxy. Se
  publican en GitHub Container Registry. Ejemplo de instalación:
  `docker run --rm -p 8080:80 ghcr.io/izquierdojl/tolochameteo:latest`.
- **VPS con Apache**: `docker-compose.yml` levanta web y proxy en `127.0.0.1`; Apache
  publica `meteo.jlizquierdo.com` con HTTPS y enruta `/aemet-*` al proxy. Guía en
  `deploy/VPS.md`.
- **Sin backend de datos**: la imagen web sirve la app estática y el proxy de solo
  lectura añade la clave de AEMET y exige el token familiar. No almacena datos, no
  registra la clave ni las query strings y no hay cuentas ni telemetría.

## 10. Entorno de desarrollo

- **Linux (Debian Stable) con KDE Plasma**. Código en `~/soft/tolochameteo`.
- SDKs en rutas de usuario: Flutter (`~/flutter`), JDK 21 y Android SDK (`~/Android/Sdk`).
- Comandos habituales: `flutter pub get`, `flutter run -d <dispositivo>`,
  `flutter analyze`, `flutter test`, `dart format .`, `bash scripts/check_changes.sh`,
  `npm run verify` y `npm run release:patch|minor|major` (manual y excepcional).
- El build Linux de Flutter usa `clang++`; si no está instalado, puede usarse el clang
  del NDK de Android en el `PATH`:
  `export PATH=~/Android/Sdk/ndk/<versión>/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH`.
- Emulador Android local y `adb` en `~/Android/Sdk/platform-tools`; dispositivos físicos
  por USB con `adb`.
- Web: `flutter run -d chrome` o `flutter build web --release`; Docker:
  `docker build -t tolochameteo:local .`.
- Proxy local: `AEMET_API_KEY=... PROXY_TOKEN=... node server/proxy.mjs` (puerto 8081).
- App con servidor por defecto:
  `flutter build apk --release --dart-define=AEMET_SERVER_URL=https://meteo.jlizquierdo.com`.

## 11. Advisories (acuerdos que no se renegocian)

1. Multiplataforma de verdad: Android, iOS, Linux y Windows; la web/Docker es una vía de
   instalación fácil, no un backend.
2. Privacidad primero: la clave de AEMET, los favoritos y la ubicación no salen del
   dispositivo; sin cuentas, sin telemetría, sin backend de datos. El despliegue web
   incluye solo un proxy de lectura para AEMET.
3. Atribución visible de AEMET, OpenStreetMap y RainViewer; los mapas son opcionales y
   requieren conexión.
4. Un change = una capacidad; changes pequeños y archivados pronto.
5. La gobernanza (`scripts/`, `AGENTS.md`, `openspec/config.yaml`) prevalece sobre los
   skills regenerados por `openspec update`; si un update pisa una regla, se re-aplica.
6. Versión `0.x` hasta que el usuario decida `1.0.0`.
7. La configuración personalizada de OpenSpec no puede perderse: el marcador y el script
   de comprobación son parte de la CI.
8. La clave de AEMET es gratuita y personal; nunca se hardcodea ni se publica. La app
   permite configurarla y la guarda localmente.
9. La previsión debe funcionar sin clave (XML público); las estaciones y la climatología
   pueden requerirla y la UI debe explicarlo.
10. La búsqueda por provincia, comunidad autónoma y cercanía es funcionalidad núcleo, no
    un extra.
11. El release de iOS queda sin firmar hasta que el usuario decida usar una cuenta Apple;
    no se promete instalación directa sin firma.
12. El modo servidor central es opcional y privado: HTTPS obligatorio (salvo localhost),
    HSTS, token familiar largo que cada dispositivo guarda en Ajustes, proxy de solo
    lectura, sin logs de clave ni query strings y sin exponer `AEMET_API_KEY` a los
    dispositivos. Los binarios y las imágenes publicados nunca incluyen el token.
13. Los avisos oficiales se obtienen del feed público CAP de AEMET y de sus XML, sin
    clave, y se filtran en el dispositivo; el proxy web solo expone `/aemet-avisos`
    público. La app no sustituye a los canales oficiales de emergencia.
14. Las notificaciones son locales y opcionales: no hay push, cuentas ni telemetría.
    Android puede comprobar en segundo plano con WorkManager; iOS es best effort y no
    funciona con la app terminada. La web solo notifica con la página abierta y permiso
    explícito. No se promete entrega inmediata.
15. Las actualizaciones salen solo de las releases de este repositorio y nunca se
    descargan ni instalan sin que el usuario lo pida. Los APK publicados mantienen la
    misma firma para poder instalarse unos sobre otros.

## 12. Estado y siguientes pasos

Capacidades entregadas: esqueleto multiplataforma, tema y shell Tolocha, favoritos con
municipio principal, catálogos locales de municipios y estaciones, previsión diaria y
horaria, sección «Ahora» en Inicio, observación y climatología de estaciones, mapas de
radar (RainViewer y AEMET), avisos oficiales CAP filtrados por favoritos, notificaciones
locales de avisos, búsqueda por provincia, comunidad y cercanía, ajustes, modo servidor
central de clave AEMET, aviso y actualización desde GitHub Releases, CI/CD y publicación.

Siguientes pasos posibles (cada uno como change nuevo): predicción de playas y montaña,
satélite y rayos embebidos, mapas offline, widgets de Android/iOS, firma y publicación en
App Store/Play Store, y exportación de datos.
