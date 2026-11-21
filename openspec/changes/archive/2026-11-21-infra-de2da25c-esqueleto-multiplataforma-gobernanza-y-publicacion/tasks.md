# Tasks

## 1. Proyecto y dependencias

- [x] 1.1 Crear el proyecto Flutter multiplataforma `com.izquierdojl.tolochameteo`
- [x] 1.2 Añadir dependencias base y `flutter_launcher_icons` a `pubspec.yaml`
- [x] 1.3 Configurar Android (permisos de red/ubicación, etiqueta, firma opcional)
- [x] 1.4 Configurar iOS (`NSLocationWhenInUseUsageDescription`), Linux, Windows y web
- [x] 1.5 Empaquetar Inter y crear el emblema SVG, icono legacy y adaptativo

## 2. Identidad y shell

- [x] 2.1 Tema centralizado pine/ochre/moss con `ColoresMeteo` y tipografía Inter
- [x] 2.2 Shell responsive con menú (Inicio, Previsión, Estaciones, Mapas, Explorar, Ajustes)
- [x] 2.3 Cabecera TolochaMeteo, marca y pantallas iniciales
- [x] 2.4 Catálogos locales de municipios y estaciones con script de generación

## 3. Gobernanza OpenSpec

- [x] 3.1 Configuración personalizada de OpenSpec con marcador y reglas del proyecto
- [x] 3.2 Scripts `new_change.sh`, `check_changes.sh`, `spec_id.py` y `bump.js`
- [x] 3.3 Script `verificar.sh` y `check_openspec_config.sh`; `npm run verify`
- [x] 3.4 `AGENTS.md`, README, `.gitignore`, commitlint y reglas de todowrite

## 4. CI/CD y publicación

- [x] 4.1 Workflow de CI con formato, análisis, tests, commitlint y builds de comprobación
- [x] 4.2 Workflow de versionado al fusionar en dev (bump + tag)
- [x] 4.3 Workflow de release con APK, iOS sin firmar, Linux, Windows y Docker
- [x] 4.4 Dockerfile multi-stage y nginx con proxy de solo lectura para AEMET
- [x] 4.5 Documentar secretos de firma Android y publicación en GHCR

## 5. Verificación

- [x] 5.1 `flutter analyze` y `flutter test` en verde con `dart format` aplicado
- [x] 5.2 Build local de APK, Linux y web correcto
- [x] 5.3 Imagen Docker construida y probada (salud, XML, radar e imagen)
- [x] 5.4 Primer push a dev y comprobación del pipeline en GitHub
- [x] 5.5 Release v0.1.1 con APK, iOS sin firmar, Linux, Windows e imagen Docker
