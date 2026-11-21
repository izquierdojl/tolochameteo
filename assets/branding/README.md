# Assets de marca

Fuente de verdad de la marca: `assets/icons/tolochameteo.svg` (sol, nube y lluvia sobre
badge pine). Los PNG de este directorio se derivan del SVG y se versionan.

## Regenerar los PNG

```bash
convert -background none -colorspace sRGB assets/icons/tolochameteo.svg \
  -resize 1024x1024 assets/branding/app_icon.png
convert -background none -colorspace sRGB assets/branding/app_icon_foreground.svg \
  -resize 1024x1024 assets/branding/app_icon_foreground.png
```

## Regenerar los iconos de plataforma

```bash
dart run flutter_launcher_icons
```

La configuración vive en el bloque `flutter_launcher_icons` de `pubspec.yaml`.
