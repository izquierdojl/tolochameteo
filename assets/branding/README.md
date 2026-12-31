# Assets de marca

Fuente de verdad de la marca: `assets/icons/tolochameteo.svg` (sol, nube y lluvia sobre
badge pine). Los PNG de este directorio se derivan del SVG y se versionan.

## Regenerar los iconos

Se regeneran todos los iconos de la aplicación con un único script reproducible:

```bash
bash scripts/generar_iconos.sh
```

Requiere Inkscape para dibujar cada PNG a su tamaño final e ImageMagick para componer los
fondos opacos y montar el `.ico` de Windows. El script actualiza:

- `assets/branding/app_icon.png` y `assets/branding/app_icon_foreground.png`.
- Android: icono clásico y primer plano adaptativo en todas las densidades. El fondo es
  `#08100B` y el margen adaptativo del 16 % se aplica en `mipmap-anydpi-v26/ic_launcher.xml`.
- iOS: `AppIcon.appiconset` sin transparencia y con el fondo completo.
- Web: favicon, iconos estándar y `maskable` sobre `#08100B`.
- Linux: iconos de 16 a 512 px y SVG en `packaging/linux/iconos/`, y el icono de 512 px
  del Flatpak.
- Windows: `windows/runner/resources/app_icon.ico` con 16, 24, 32, 48, 64, 128 y 256 px
  a 8 bits por canal.
