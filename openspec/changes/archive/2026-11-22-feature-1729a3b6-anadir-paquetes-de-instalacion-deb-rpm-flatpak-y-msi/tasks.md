# Tasks

## 1. Assets de empaquetado

- [x] 1.1 Crear `packaging/linux/tolochameteo.desktop`, copiar el icono a
  `packaging/linux/tolochameteo.png`, la plantilla `control` del `.deb` y el spec
  `tolochameteo.spec` del RPM; verificar que el `.deb` se construye con `dpkg-deb` desde
  un bundle de prueba
- [x] 1.2 Crear el manifiesto Flatpak y su `.desktop` en `packaging/flatpak/`, con runtime
  GNOME 46, permisos de red/display/GeoClue y el bundle como fuente; validar el JSON y
  revisar las rutas de instalación
- [x] 1.3 Crear `packaging/windows/tolochameteo.wxs` y el icono de empaquetado; validar
  el XML de WiX y revisar que instala el contenido del runner, los accesos y el icono
- [x] 1.4 Añadir `packaging/README.md` con los comandos de instalación de cada formato

## 2. Release

- [x] 2.1 Ampliar el job `linux` de `release.yml`: instalar `rpm`, construir `.deb` y
  `.rpm`, checksums, subir el bundle como artefacto `linux-bundle`; validar el YAML
- [x] 2.2 Añadir el job `flatpak` a `release.yml`: descargar `linux-bundle`, instalar
  Flatpak/Flathub/GNOME 46, construir y subir el `.flatpak`; validar el YAML
- [x] 2.3 Ampliar el job `windows`: instalar WiX v4, construir el `.msi`, checksum y
  subirlo con el `zip`; validar el YAML
- [x] 2.4 Actualizar `publicar` para incluir `flatpak` y descargar su artefacto; revisar
  que los cuatro paquetes llegan al release con nombres estables

## 3. Documentación

- [x] 3.1 Actualizar la sección de instalación del README con `.deb`, `.rpm`, Flatpak y
  `.msi`, sus comandos y enlaces estables
- [x] 3.2 Actualizar AGENTS.md §8/§9 y `openspec/config.yaml` con los nuevos artefactos y
  jobs; verificar `npm run check:openspec`

## 4. Verificación

- [x] 4.1 Construir un `.deb` local desde el bundle de debug y comprobar con `dpkg-deb
  -I`/`-c` el control, las dependencias, el lanzador y el icono
- [x] 4.2 Validar el spec de RPM, el JSON de Flatpak y el WXS; si hay `rpmbuild`
  disponible, construir el RPM localmente; ejecutar `bash -n` y parsear los workflows
- [x] 4.3 Ejecutar `npm run verify` y comprobar formato, análisis, tests y checks de
  OpenSpec en verde

## Workflow follow-up

- Fusionar el change en `dev`, preparar la siguiente release y verificar en la página de
  la release que aparecen `.deb`, `.rpm`, `.flatpak` y `.msi` con sus checksums.
- Archivar el change tras la revisión.
