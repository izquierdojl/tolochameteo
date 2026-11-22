# Tasks

## 1. Corrección del empaquetado

- [x] 1.1 Añadir `chmod +x /app/tolochameteo/tolochameteo` al manifiesto Flatpak y
  validar el JSON con `jq`
- [x] 1.2 Normalizar el permiso del bundle descargado en el job `flatpak` de
  `release.yml` y validar el YAML

## 2. Verificación

- [x] 2.1 Simular un bundle sin bit de ejecución y comprobar que la secuencia del
  manifiesto deja el binario ejecutable
- [x] 2.2 Ejecutar `npm run verify` (formato, análisis, tests y checks de OpenSpec) en
  verde

## Workflow follow-up

- Fusionar el change en `dev`, preparar la siguiente release y comprobar que
  `flatpak run com.izquierdojl.tolochameteo` arranca desde el `.flatpak` publicado.
- Archivar el change tras la verificación.
