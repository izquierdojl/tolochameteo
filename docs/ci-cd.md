# CI/CD

## Workflows

### `ci.yml`

Se ejecuta en PRs a `dev` y `main` y en push a `dev`.

- `scripts/check_changes.sh` y `scripts/check_openspec_config.sh`.
- `dart format`, `flutter analyze` y `flutter test`.
- Commitlint en PRs.
- Builds de comprobación de APK, web y Linux en `dev`; en PRs a `main` solo
  calidad.

### `prepare-release.yml`

Manual, sobre `dev`:

1. Comprueba que la CI de la punta de `dev` está en verde.
2. Analiza los commits desde el último tag.
3. Ejecuta `node scripts/bump.js <bump> --no-tag`, que sincroniza `pubspec.yaml`
   y `package.json` y crea `chore(release): vX.Y.Z`.
4. Empuja a `dev` sin crear tag.

No publica nada.

### `release.yml`

Se dispara al fusionar en `main` o manualmente:

1. Lee la versión y crea el tag `vX.Y.Z` sobre `main` (o reutiliza el existente).
2. Construye y publica:
   - APK Android (firmado si hay secretos; si no, APK de comprobación).
   - iOS sin firmar (`flutter build ios --release --no-codesign`).
   - Linux `tar.gz`, `.deb`, `.rpm` y Flatpak.
   - Windows `zip` y `.msi`.
   - Imagen web en `ghcr.io/izquierdojl/tolochameteo`.
   - Imagen del proxy en `ghcr.io/izquierdojl/tolochameteo-proxy`.
3. Sincroniza `main` en `dev`; si hay conflicto, el job falla y se resuelve a
   mano antes de preparar otra release.

## Artefactos con nombres estables

Los enlaces de descarga directa usan nombres fijos:

- `tolochameteo.apk`
- `tolochameteo-ios-unsigned.zip`
- `tolochameteo-linux-x86_64.tar.gz`
- `tolochameteo-amd64.deb`
- `tolochameteo-x86_64.rpm`
- `tolochameteo-x86_64.flatpak`
- `tolochameteo-windows-x64.zip`
- `tolochameteo-windows-x64.msi`

Cada paquete de escritorio lleva su checksum SHA-256.

## Secretos

- `AEMET_API_KEY`: solo en el servidor o en el entorno local.
- `PROXY_TOKEN`: token familiar del proxy; solo en el `.env` del servidor y en los
  dispositivos. No es un secreto de GitHub: `scripts/check_sin_token.sh` hace fallar
  la CI si vuelve a los workflows.
- `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` y
  `ANDROID_KEY_PASSWORD`: firma del APK.

Nunca se commitean keystores, claves ni tokens. Las releases son
públicas, así que ningún binario puede llevar el token del proxy.

## Docker y VPS

- `Dockerfile`: build multi-stage de Flutter web + nginx.
- `docker-compose.yml`: web y proxy en `127.0.0.1`.
- `deploy/apache-meteo.conf`: publicación HTTPS de `meteo.jlizquierdo.com` y
  rutas `/aemet-*` al proxy.
- Guía completa: [../deploy/VPS.md](../deploy/VPS.md).

## Reproducir un build en local

```bash
flutter pub get
flutter build apk --release
flutter build linux --release
flutter build web --release
```

Para el APK firmado hacen falta el keystore y las variables de entorno; sin
ellas se obtiene un APK de comprobación. Para los paquetes de escritorio, consulta
[../packaging/README.md](../packaging/README.md).
