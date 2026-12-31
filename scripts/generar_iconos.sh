#!/usr/bin/env bash
set -euo pipefail

if ! command -v inkscape >/dev/null 2>&1; then
  echo "Error: se necesita Inkscape para generar los iconos y no está en el PATH." >&2
  exit 1
fi

if ! command -v magick >/dev/null 2>&1; then
  echo "Error: se necesita ImageMagick (magick) para componer los iconos y no está en el PATH." >&2
  exit 1
fi

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SVG_MARCA="$RAIZ/assets/icons/tolochameteo.svg"
SVG_PRIMER_PLANO="$RAIZ/assets/branding/app_icon_foreground.svg"
FONDO="#08100B"
APP_ID="com.izquierdojl.tolochameteo"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

dibujar() {
  local svg="$1"
  local salida="$2"
  local tam="$3"
  mkdir -p "$(dirname "$salida")"
  if ! inkscape "$svg" \
    --export-type=png \
    --export-filename="$salida" \
    --export-width="$tam" \
    --export-height="$tam"; then
    echo "Error: Inkscape no pudo generar $salida desde $svg." >&2
    return 1
  fi
  magick "$salida" -strip -depth 8 -define png:color-type=6 "$salida"
}

opaco() {
  local origen="$1"
  local salida="$2"
  mkdir -p "$(dirname "$salida")"
  magick "$origen" -background "$FONDO" -alpha remove -alpha off -strip -depth 8 -define png:color-type=2 "$salida"
}

dibujar "$SVG_MARCA" "$RAIZ/assets/branding/app_icon.png" 1024
dibujar "$SVG_PRIMER_PLANO" "$RAIZ/assets/branding/app_icon_foreground.png" 1024

declare -A ANDROID_CLASICO=(
  [mdpi]=48
  [hdpi]=72
  [xhdpi]=96
  [xxhdpi]=144
  [xxxhdpi]=192
)
for densidad in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  dibujar "$SVG_MARCA" \
    "$RAIZ/android/app/src/main/res/mipmap-$densidad/ic_launcher.png" \
    "${ANDROID_CLASICO[$densidad]}"
done

declare -A ANDROID_ADAPTATIVO=(
  [mdpi]=108
  [hdpi]=162
  [xhdpi]=216
  [xxhdpi]=324
  [xxxhdpi]=432
)
for densidad in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  dibujar "$SVG_PRIMER_PLANO" \
    "$RAIZ/android/app/src/main/res/drawable-$densidad/ic_launcher_foreground.png" \
    "${ANDROID_ADAPTATIVO[$densidad]}"
done

IOS_DIR="$RAIZ/ios/Runner/Assets.xcassets/AppIcon.appiconset"
IOS_ICONOS=(
  "Icon-App-20x20@1x.png:20"
  "Icon-App-20x20@2x.png:40"
  "Icon-App-20x20@3x.png:60"
  "Icon-App-29x29@1x.png:29"
  "Icon-App-29x29@2x.png:58"
  "Icon-App-29x29@3x.png:87"
  "Icon-App-40x40@1x.png:40"
  "Icon-App-40x40@2x.png:80"
  "Icon-App-40x40@3x.png:120"
  "Icon-App-57x57@1x.png:57"
  "Icon-App-57x57@2x.png:114"
  "Icon-App-60x60@2x.png:120"
  "Icon-App-60x60@3x.png:180"
  "Icon-App-50x50@1x.png:50"
  "Icon-App-50x50@2x.png:100"
  "Icon-App-72x72@1x.png:72"
  "Icon-App-72x72@2x.png:144"
  "Icon-App-76x76@1x.png:76"
  "Icon-App-76x76@2x.png:152"
  "Icon-App-83.5x83.5@2x.png:167"
  "Icon-App-1024x1024@1x.png:1024"
)
for entrada in "${IOS_ICONOS[@]}"; do
  archivo="${entrada%%:*}"
  tam="${entrada##*:}"
  dibujar "$SVG_MARCA" "$TMP/ios.png" "$tam"
  opaco "$TMP/ios.png" "$IOS_DIR/$archivo"
done

dibujar "$SVG_MARCA" "$RAIZ/web/favicon.png" 32
dibujar "$SVG_MARCA" "$RAIZ/web/icons/Icon-192.png" 192
dibujar "$SVG_MARCA" "$RAIZ/web/icons/Icon-512.png" 512
dibujar "$SVG_MARCA" "$TMP/maskable-192.png" 192
opaco "$TMP/maskable-192.png" "$RAIZ/web/icons/Icon-maskable-192.png"
dibujar "$SVG_MARCA" "$TMP/maskable-512.png" 512
opaco "$TMP/maskable-512.png" "$RAIZ/web/icons/Icon-maskable-512.png"

for tam in 16 32 48 64 128 256 512; do
  dibujar "$SVG_MARCA" \
    "$RAIZ/packaging/linux/iconos/${tam}x${tam}/apps/$APP_ID.png" \
    "$tam"
done
mkdir -p "$RAIZ/packaging/linux/iconos/scalable/apps"
cp "$SVG_MARCA" "$RAIZ/packaging/linux/iconos/scalable/apps/$APP_ID.svg"

dibujar "$SVG_MARCA" "$RAIZ/packaging/flatpak/tolochameteo.png" 512

for tam in 256 128 64 48 32 24 16; do
  dibujar "$SVG_MARCA" "$TMP/ico-$tam.png" "$tam"
done
mkdir -p "$RAIZ/windows/runner/resources"
magick \
  "$TMP/ico-256.png" \
  "$TMP/ico-128.png" \
  "$TMP/ico-64.png" \
  "$TMP/ico-48.png" \
  "$TMP/ico-32.png" \
  "$TMP/ico-24.png" \
  "$TMP/ico-16.png" \
  -strip \
  -depth 8 \
  "$RAIZ/windows/runner/resources/app_icon.ico"

echo "Iconos generados correctamente."
