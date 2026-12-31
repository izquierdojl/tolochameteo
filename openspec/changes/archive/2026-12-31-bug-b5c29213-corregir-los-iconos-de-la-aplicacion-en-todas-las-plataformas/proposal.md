# Proposal: Corregir los iconos de la aplicación en todas las plataformas (bug)

## Why

En Linux (`.deb`) TolochaMeteo aparece en el menú con un icono genérico `?`. Al investigarlo
aparecen tres fallos independientes, y uno afecta a todas las plataformas:

1. **Imagen dañada**: `assets/branding/app_icon.png` y sus derivados son un cuadrado casi
   negro. ImageMagick no dibujó los degradados del SVG de marca, que es correcto.
2. **Icono en una ruta que no se consulta**: `.deb` y `.rpm` solo lo instalan en
   `hicolor/1024x1024`, tamaño que el tema `hicolor` no declara.
3. **Ventana sin asociar a su lanzador**: la app se identifica como
   `com.izquierdojl.tolochameteo` y el lanzador se llama `tolochameteo.desktop`.

## What Changes

- Todos los iconos se regeneran desde el SVG de marca con un único script reproducible.
  El comando documentado hoy ya no funciona: `flutter_launcher_icons` no es dependencia.
- **Linux (`.deb`, `.rpm`)**: icono en tamaños estándar y vectorial; lanzador e icono
  pasan a llamarse como el identificador de la app.
- **Linux (Flatpak)**: icono regenerado; nombres y rutas ya eran correctos.
- **Windows (`zip`, `.msi`)**: `.ico` con varios tamaños a 8 bits por canal; los accesos
  directos usan el icono del ejecutable.
- **Android**: icono clásico regenerado y gotas de lluvia visibles en el adaptativo.
- **iOS y web/Docker**: iconos y favicon regenerados.
- La pantalla Acerca de muestra el icono correcto, porque usa el mismo PNG.
- Una prueba automática falla si un icono vuelve a salir negro o falta un tamaño.

## Capabilities

### New Capabilities
- `iconos-aplicacion`: icono de marca reconocible en cada plataforma e integración con el
  menú, la ventana y los accesos directos del sistema.

### Modified Capabilities

Ninguna.

## Impact

- `assets/branding/`, `packaging/`, `windows/runner/resources/`, `web/`,
  `android/app/src/main/res/`, `ios/Runner/Assets.xcassets/`.
- `linux/runner/my_application.cc`, `.github/workflows/release.yml`, `pubspec.yaml`
  (se retira la configuración huérfana de `flutter_launcher_icons`).
- Script nuevo en `scripts/` y prueba nueva en `test/`. Sin dependencias nuevas de la app.
- Quien tenga anclado el lanzador del `.deb` o `.rpm` tendrá que anclarlo de nuevo.
- Sin cambios en datos, red, permisos ni funcionamiento sin conexión.

## Fuera de alcance

- Publicar AppImage: hoy no se genera, sería una funcionalidad nueva.
- Añadir lanzador o instalación de icono al `tar.gz`.
- Rediseñar la marca o cambiar el SVG original.
- Icono monocromo de Android y firma de paquetes.
