# Desarrollo

## Requisitos

- Flutter estable, en la versión de `.fvmrc`, y Dart 3.14. Para actualizarlo, cambia
  ese número: la CI, las releases y la imagen Docker lo leen de ahí.
- Node.js 24 y npm.
- Para Android: JDK 21 y Android SDK.
- Para Linux: clang, cmake, ninja, pkg-config, GTK 3, liblzma y libgeoclue.
- Para Windows: Visual Studio con las herramientas de escritorio de C++.
- Para iOS: macOS con Xcode (el release se publica sin firmar).

## Puesta en marcha

```bash
flutter pub get
flutter run -d linux       # o android, windows, chrome…
```

Dispositivos disponibles:

```bash
flutter devices
flutter emulators
```

## Verificación

El comando único del proyecto es:

```bash
npm run verify
```

Ejecuta la comprobación de OpenSpec, el formato, `flutter analyze` y
`flutter test`. También puedes lanzar cada paso por separado:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
bash scripts/check_changes.sh
bash scripts/check_openspec_config.sh
```

Los tests usan fixtures de AEMET en `test/fixtures/`; no necesitan red ni claves.

## Builds

```bash
flutter build apk --release
flutter build linux --release
flutter build web --release
flutter build windows --release
```

Para incluir el servidor central en una compilación solo para ti:

```bash
flutter build apk --release \
  --dart-define=AEMET_SERVER_URL=https://meteo.jlizquierdo.com \
  --dart-define=PROXY_TOKEN="$(cat ~/keystores/tolochameteo/proxy_token.txt)"
```

No commitees el token ni publiques ese binario: las releases no lo llevan.

Un APK compilado en local lleva la firma de depuración: Android no deja instalar encima
el de las releases, así que la actualización desde la app fallará al confirmarla.

### Linux y clang

El build Linux de Flutter usa `clang++`. Si no está instalado, puedes usar el clang
del NDK de Android:

```bash
export PATH=~/Android/Sdk/ndk/<versión>/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
flutter build linux --release
```

## Android

El emulador y `adb` viven en `~/Android/Sdk`. Para instalar un APK de depuración:

```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -n com.izquierdojl.tolochameteo/.MainActivity
```

Los favoritos y el tema se guardan en `shared_preferences`; en un emulador de
depuración puedes inspeccionarlos con:

```bash
adb shell run-as com.izquierdojl.tolochameteo \
  cat shared_prefs/FlutterSharedPreferences.xml
```

## Proxy local

El proxy necesita una clave de AEMET y un token familiar:

```bash
AEMET_API_KEY=... PROXY_TOKEN=... node server/proxy.mjs
```

Escucha en el puerto 8081. Para que la app lo use:

```bash
flutter run -d linux \
  --dart-define=AEMET_SERVER_URL=http://localhost:8081 \
  --dart-define=PROXY_TOKEN=...
```

En la web servida por el mismo origen, la app usa rutas relativas y el proxy se
publica bajo `/aemet-api` y `/aemet-sh`.

## Docker

```bash
docker build -t tolochameteo:local .
docker run --rm -p 8080:80 tolochameteo:local
```

El `docker-compose.yml` levanta la web y el proxy en loopback. Ver
[servidor-central.md](servidor-central.md) y [../deploy/VPS.md](../deploy/VPS.md).

## Problemas habituales

- **Lock de Flutter**: espera a que termine el comando anterior o revisa
  `~/.flutter_tool_state`.
- **Dependencias raras**: `flutter clean && flutter pub get`.
- **Iconos o fuentes**: comprueba que `assets/fonts/` y `assets/icons/` están
  declarados en `pubspec.yaml`.
- **Build Linux sin clang**: usa el `PATH` del NDK indicado arriba.
- **AEMET limita las peticiones**: espera unos minutos; la app reintenta y la
  previsión tiene el XML público como alternativa.
- **Estaciones sin datos**: necesitan clave de AEMET o servidor central; la UI lo
  explica y no hace peticiones sin clave.
