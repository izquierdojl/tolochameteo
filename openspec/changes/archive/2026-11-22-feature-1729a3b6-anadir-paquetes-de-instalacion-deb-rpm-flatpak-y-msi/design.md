# Design

## Context

`release.yml` construye el bundle Linux con `flutter build linux --release` y lo publica
como `tar.gz`; en Windows genera un `zip` del directorio del runner. La app usa GTK3, el
ID `com.izquierdojl.tolochameteo`, y ya tiene un icono de app en
`assets/branding/app_icon.png` (1024×1024) y `windows/runner/resources/app_icon.ico`.
El flujo de release nuevo etiqueta `main`, construye desde el tag y publica todos los
artefactos desde el job `publicar`.

## Goals / Non-Goals

**Goals:**

- Producir `.deb`, `.rpm`, `.flatpak` y `.msi` reproducibles en cada release.
- Integrar la app en el escritorio (menú, icono, lanzador) sin cambios de código.
- Mantener nombres estables, checksums y el resto de artefactos actuales.

**Non-Goals:**

- Firmar los paquetes o publicarlos en repositorios/tiendas.
- Soportar ARM ni otras arquitecturas.
- Cambiar el runtime, las dependencias de la app o su comportamiento.

## Decisions

1. **`.deb` con `dpkg-deb`, sin dependencias extra.**
   - Se prepara `pkgroot/` con:
     - `opt/tolochameteo/` (bundle de Flutter);
     - `usr/bin/tolochameteo` como enlace a `/opt/tolochameteo/tolochameteo`;
     - `usr/share/applications/tolochameteo.desktop`;
     - `usr/share/icons/hicolor/1024x1024/apps/tolochameteo.png`;
     - `DEBIAN/control` generado desde `packaging/linux/control` con la versión.
   - Dependencias declaradas: `libgtk-3-0`, `libblkid1`, `liblzma5`, `libgeoclue-2-0`.
   - `dpkg-deb --root-owner-group --build` genera el paquete y se renombra a
     `tolochameteo-amd64.deb`.
   - Alternativa descartada: `fpm`; añade Ruby y no aporta nada frente a `dpkg-deb` para
     Debian.

2. **`.rpm` con `rpmbuild` y un spec versionado.**
   - `packaging/linux/tolochameteo.spec` instala el mismo layout en `/opt` y usa
     `Requires: gtk3, libblkid, xz-libs, geoclue2`.
   - El workflow pasa `--define "version $VERSION"` y `--define "_sourcedir $PWD"` para
     que el `%install` copie el bundle y los assets del repo.
   - El resultado se renombra a `tolochameteo-x86_64.rpm`.
   - Alternativa descartada: `fpm` para RPM; el spec es explícito y no necesita Ruby.

3. **Flatpak con runtime GNOME y bundle precompilado.**
   - `packaging/flatpak/com.izquierdojl.tolochameteo.json` usa
     `org.gnome.Platform//46` y `org.gnome.Sdk//46` (incluye GTK3).
   - El job `flatpak` depende del job `linux` y descarga el artefacto `linux-bundle` en
     `packaging/flatpak/bundle`; no reconstruye Flutter dentro del sandbox.
   - El manifiesto copia el bundle a `/app/tolochameteo`, crea `/app/bin/tolochameteo`
     y instala el `.desktop` y el icono con el ID de la app.
   - Permisos: red, Wayland/X11, IPC, DRM, portal de escritorio y GeoClue2 para la
     ubicación; sin acceso al home completo.
   - `flatpak-builder --repo` + `flatpak build-bundle` generan
     `tolochameteo-x86_64.flatpak`.
   - Alternativa descartada: compilar Flutter dentro de Flatpak; alarga el build y exige
     el SDK de Flutter en el sandbox.

4. **MSI con WiX v4 en el runner de Windows.**
   - `packaging/windows/tolochameteo.wxs` instala `build/windows/x64/runner/Release` en
     `Program Files\TolochaMeteo`, crea accesos en Inicio y escritorio, y usa el icono
     existente.
   - El job instala WiX v4 con `dotnet tool install --tool-path` y ejecuta
     `wix build -arch x64` con `Version`, `SourceDir` e `IconPath`.
   - Resultado `tolochameteo-windows-x64.msi`, con checksum.
   - Alternativa descartada: `wixl`/`msitools` en Linux; el runner de Windows ya tiene
     .NET y WiX es la herramienta nativa.

5. **Workflow y artefactos.**
   - Job `linux`: instala `rpm`, construye el bundle, `tar.gz`, `.deb` y `.rpm`; sube
     `linux` (paquetes) y `linux-bundle` (bundle para Flatpak).
   - Job `flatpak`: `needs: [preparar, linux]`, descarga `linux-bundle`, instala
     Flatpak/Flathub/GNOME 46, construye y sube `flatpak`.
   - Job `windows`: añade el MSI al artefacto `windows`.
   - Job `publicar`: añade `flatpak` a `needs` y descarga su artefacto; el resto de
     paquetes llegan con `linux` y `windows`.
   - Nombres estables: `tolochameteo-amd64.deb`, `tolochameteo-x86_64.rpm`,
     `tolochameteo-x86_64.flatpak`, `tolochameteo-windows-x64.msi`.
   - Todos los paquetes llevan `.sha256`.

6. **Documentación.**
   - README: enlaces de descarga e instalación para cada formato.
   - AGENTS.md §8/§9: artefactos y jobs nuevos.
   - `openspec/config.yaml`: mención de los paquetes en el release.

## Risks / Trade-offs

- **Dependencias de distro** → se declaran las bibliotecas GTK/GeoClue habituales; si
  una distro usa otros nombres, el paquete se instala igual y el usuario resuelve la
  dependencia. Se documenta.
- **Flatpak tarda y descarga el runtime** → job separado con timeout de 45 min; si falla,
  el resto de artefactos no se publica (el `publicar` lo requiere) y se puede reintentar
  el workflow desde el tag.
- **WiX v4 y rutas con espacios** → se pasan `SourceDir`/`IconPath` como variables y se
  usa `-arch x64`; el WXS se valida como XML.
- **Paquetes sin firma** → se publican con checksums SHA-256; la firma queda fuera de
  alcance.
- **Icono de 1024 px en hicolor** → se instala en `hicolor/1024x1024`, que es el tamaño
  real del PNG; los escritorios lo escalan.

## Migration Plan

Sin migración de datos ni cambios de app. Los paquetes aparecen en la siguiente release;
el `tar.gz` y el `zip` se mantienen. Si un formato falla de forma persistente, se puede
retirar del `publicar`/README sin afectar a los demás.
