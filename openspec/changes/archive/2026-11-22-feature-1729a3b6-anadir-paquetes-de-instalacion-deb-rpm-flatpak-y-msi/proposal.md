# Proposal

## Why

En Linux y Windows la app se publica como `tar.gz` y `zip`, que obligan a descomprimir y
lanzar el binario a mano. Los usuarios de escritorio esperan paquetes instalables que
integren la app en el menú, el icono y el gestor de paquetes. Publicar `.deb`, `.rpm`,
Flatpak y `.msi` reduce la fricción sin tocar el código de la app.

## What Changes

- El release de Linux publica, además del `tar.gz`:
  - **`.deb`** para Debian/Ubuntu (amd64), instalable con `apt install ./...`.
  - **`.rpm`** para Fedora/openSUSE (x86_64).
  - **`.flatpak`** para el escritorio (x86_64), con la app y sus permisos.
- El release de Windows publica, además del `zip`, un **`.msi`** (x64) con accesos
  directos en el menú Inicio y el escritorio.
- Nuevos assets de empaquetado: `.desktop`, icono, plantilla de control `.deb`, spec de
  RPM, manifiesto Flatpak y definición WiX del MSI.
- El workflow de release construye y adjunta los paquetes con nombres estables y
  checksums SHA-256, igual que el resto de artefactos.
- README, AGENTS.md y la configuración de OpenSpec documentan los nuevos artefactos.

## Capabilities

No cambia el comportamiento de la app. Es empaquetado y distribución; se marca
`skip_specs: true`.

## Impact

- `packaging/` con los assets de `.deb`, RPM, Flatpak y MSI.
- `.github/workflows/release.yml`: job de Linux ampliado, job nuevo de Flatpak y job de
  Windows ampliado.
- README.md, AGENTS.md y openspec/config.yaml.
- Sin cambios en código Dart, dependencias de la app ni datos.

## Fuera de alcance

- Firmar los paquetes (GPG, Authenticode) o publicar en repositorios/tiendas.
- Autoactualización, AppImage, Snap, AUR o ARM.
- Cambiar los binarios, permisos o el comportamiento de la app.
- Sustituir el `tar.gz` o el `zip`; se mantienen.
