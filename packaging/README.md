# Paquetes de instalación

Assets para generar los instaladores de escritorio en el workflow de release.

## Linux

- `linux/control`: plantilla del paquete `.deb` (se sustituye `@VERSION@`).
- `linux/tolochameteo.spec`: spec de RPM (se sustituye `@VERSION@`).
- `linux/tolochameteo.desktop`: lanzador común.
- `linux/tolochameteo.png`: icono de 1024×1024.

Instalación:

```bash
sudo apt install ./tolochameteo-amd64.deb
sudo dnf install ./tolochameteo-x86_64.rpm
flatpak install --user ./tolochameteo-x86_64.flatpak
```

## Windows

- `windows/tolochameteo.wxs`: definición WiX v4 del MSI.

```powershell
msiexec /i tolochameteo-windows-x64.msi
```

## Flatpak

- `flatpak/com.izquierdojl.tolochameteo.json`: manifiesto con el runtime GNOME 49.
- `flatpak/com.izquierdojl.tolochameteo.desktop`: lanzador con el ID de la app.
- `flatpak/tolochameteo.png`: icono de 512×512 para Flatpak.

El workflow copia el bundle Linux y el icono a `packaging/flatpak/` antes de construir.
