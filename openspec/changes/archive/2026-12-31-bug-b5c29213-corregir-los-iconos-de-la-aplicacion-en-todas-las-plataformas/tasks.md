# Tasks

Cada grupo termina con `flutter analyze` y `flutter test` en verde.

## 1. Generación de iconos

- [x] 1.1 Crear `test/iconos_plataforma_test.dart` con la comprobación de color de `app_icon.png` y `app_icon_foreground.png`; verificar que falla con los iconos actuales
- [x] 1.2 Crear `scripts/generar_iconos.sh` con Inkscape para los PNG de `assets/branding/`; verificar que la prueba 1.1 pasa y que sin Inkscape en el `PATH` termina con error claro
- [x] 1.3 Quitar el bloque `flutter_launcher_icons` de `pubspec.yaml` y documentar el script en `assets/branding/README.md`; verificar que `flutter pub get` funciona y que no quedan referencias al comando antiguo

## 2. Android, iOS y web

- [x] 2.1 Generar los iconos clásicos y el primer plano adaptativo de Android en todas las densidades; verificar con la prueba ampliada (sol, nube y gotas) y `flutter build apk`
- [x] 2.2 Generar los iconos de iOS sin transparencia con los tamaños actuales de `AppIcon.appiconset`; verificar con la prueba que son opacos y muestran la marca
- [x] 2.3 Generar favicon, iconos web y `maskable`; verificar con la prueba y `flutter build web --release`

## 3. Linux

- [x] 3.1 Generar `packaging/linux/iconos/` (16 a 512 px y SVG) y el PNG de 512 px del Flatpak, y retirar `packaging/linux/tolochameteo.png`; verificar tamaños y color con la prueba
- [x] 3.2 Renombrar el lanzador a `com.izquierdojl.tolochameteo.desktop` y actualizar su `Icon`; verificar con la prueba que coincide con `APPLICATION_ID` y, si está disponible, con `desktop-file-validate`
- [x] 3.3 Actualizar el `.deb` en `release.yml` y `tolochameteo.spec` para instalar lanzador, tamaños y SVG; verificar con la prueba y listando un `.deb` local con `dpkg-deb -c`
- [x] 3.4 Añadir `gtk_window_set_default_icon_name(APPLICATION_ID)` al runner; verificar con `flutter build linux --release`
- [x] 3.5 Actualizar `packaging/README.md` con los nombres nuevos, el anclaje y la convivencia con Flatpak; verificar que no quedan referencias a los archivos retirados

## 4. Windows

- [x] 4.1 Generar `app_icon.ico` con 16, 24, 32, 48, 64, 128 y 256 px a 8 bits por canal; verificar tamaños, profundidad y color con la prueba
- [x] 4.2 Quitar `Icon` de los accesos directos del MSI y renombrar el recurso a `AppIcon.ico`; verificar con la prueba que `ARPPRODUCTICON` apunta a un icono existente

## 5. Integración

- [x] 5.1 Instalar el `.deb` local en Debian con KDE; verificar que GTK encuentra `com.izquierdojl.tolochameteo` en `/usr/share/icons` y que el menú, la ventana y la barra de tareas muestran el icono
- [x] 5.2 Ejecutar `npm run verify`; verificar que termina en verde

## Workflow follow-up

- Con la primera release, revisar el icono en Windows (`.msi` y `zip`), `.rpm`, Flatpak e iOS.
- Archivar el change con código y specs commiteados en `dev`.
