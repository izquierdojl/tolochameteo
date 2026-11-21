# Proposal

## Why

TolochaMeteo necesita una base técnica y de gobernanza antes de crecer: un proyecto
Flutter multiplataforma, identidad visual Tolocha, estructura de código, catálogos
locales, verificación automatizada, y un pipeline que publique APK, iOS sin firmar,
Linux, Windows y una imagen Docker web. Sin esta base, cada funcionalidad posterior
duplicaría decisiones y no habría red de seguridad en CI.

## What Changes

- Proyecto Flutter (`com.izquierdojl.tolochameteo`) para Android, iOS, Linux, Windows y
  web; versionado `0.1.0+1`, Dart estricto y dependencias base (`provider`, `http`,
  `shared_preferences`, `geolocator`, `flutter_map`, `latlong2`, `fl_chart`, `intl`,
  `flutter_svg`, `url_launcher`, `package_info_plus`, `xml`, `material_ui`,
  `cupertino_ui`).
- Tema centralizado pine/ochre/moss con Inter, claro/oscuro/sistema, extensión
  `ColoresMeteo` y shell responsive (drawer en móvil, menú permanente en escritorio) con
  las secciones Inicio, Previsión, Estaciones, Mapas, Explorar y Ajustes.
- Marca TolochaMeteo: emblema SVG de sol, nube y lluvia; iconos Android/iOS/web/Windows
  generados con `flutter_launcher_icons`; fuentes Inter empaquetadas.
- Catálogos locales de municipios (INE/IGN) y estaciones (inventario AEMET) para que la
  búsqueda funcione sin API.
- Gobernanza OpenSpec: scripts `new_change.sh`, `check_changes.sh`, `spec_id.py`,
  `check_openspec_config.sh`, `bump.js`, `verificar.sh`; configuración personalizada
  protegida con marcador `tolochameteo:config-personalizada`.
- CI (calidad + builds de comprobación), versionado automático al fusionar en `dev` y
  release multiplataforma con Docker/GHCR.
- Dockerfile multi-stage con Flutter 3.50.1 + nginx y proxy de solo lectura para AEMET
  (necesario por CORS en la web).
- `AGENTS.md`, README, `.gitignore`, commitlint y reglas de todowrite.

## Capabilities

### New Capabilities

_(ninguna: es infraestructura; no cambia comportamiento observable del producto)_

### Modified Capabilities

_(ninguna)_

## Impact

- Repo nuevo `izquierdojl/tolochameteo` con ramas `main` y `dev`.
- Código: `lib/app`, `lib/core`, `lib/features` (esqueletos), `android/`, `ios/`,
  `linux/`, `windows/`, `web/`.
- Dependencias de build y workflows de GitHub Actions.
- Secretos opcionales de firma Android en GitHub (`ANDROID_KEYSTORE_*`).
- Imagen pública en `ghcr.io/izquierdojl/tolochameteo`.

## Fuera de alcance

- Implementación funcional de favoritos, previsión, estaciones y mapas (tienen sus
  propios changes).
- Publicación en Play Store/App Store y firma iOS.
- Backend de datos, cuentas o sincronización.
