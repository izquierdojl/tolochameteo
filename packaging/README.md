# Paquetes de instalación

Assets para generar los instaladores de escritorio en el workflow de release.

## Linux

- `linux/control`: plantilla del paquete `.deb` (se sustituye `@VERSION@`).
- `linux/tolochameteo.spec`: spec de RPM (se sustituye `@VERSION@`).
- `linux/com.izquierdojl.tolochameteo.desktop`: lanzador común con el identificador de la
  app.
- `linux/iconos/`: iconos de 16 a 512 px y SVG con el nombre
  `com.izquierdojl.tolochameteo`, en la estructura de carpetas de `hicolor`.

Instalación:

```bash
sudo apt install ./tolochameteo-amd64.deb
sudo dnf install ./tolochameteo-x86_64.rpm
flatpak install --user ./tolochameteo-x86_64.flatpak
```

El lanzador y el icono usan el identificador `com.izquierdojl.tolochameteo`. Si tenías
anclado el lanzador de una versión anterior, vuelve a anclarlo para que use el nuevo
nombre. El `.deb`, el `.rpm` y el Flatpak comparten identificador, así que conviene
instalar y usar un único formato; si conviven, el escritorio mostrará una sola entrada.

## Windows

- `windows/tolochameteo.wxs`: definición WiX v4 del MSI.
- El recurso `AppIcon.ico` del MSI y el icono del ejecutable apuntan a
  `windows/runner/resources/app_icon.ico`.

```powershell
msiexec /i tolochameteo-windows-x64.msi
```

## Flatpak

- `flatpak/com.izquierdojl.tolochameteo.json`: manifiesto con el runtime GNOME 49.
- `flatpak/com.izquierdojl.tolochameteo.desktop`: lanzador con el ID de la app.
- `flatpak/tolochameteo.png`: icono de 512×512 para Flatpak.

El workflow copia el bundle Linux y el icono a `packaging/flatpak/` antes de construir.
