# Proposal

## Why

El `.flatpak` publicado instala el binario de Flutter en
`/app/tolochameteo/tolochameteo` con modo `0644`. Al ejecutar
`flatpak run com.izquierdojl.tolochameteo`, el wrapper `/app/bin/tolochameteo` arranca,
pero su `exec` del binario real falla con `Permiso denegado`.

La causa está en el workflow: el job `flatpak` descarga el bundle Linux como artefacto
de GitHub Actions, que no conserva los permisos de archivo. El manifiesto copia el
bundle con `cp -r` y solo asigna `0755` al wrapper. El `tar.gz`, el `.deb` y el `.rpm`
no se ven afectados porque se empaquetan en el mismo job que compila.

## What Changes

- Añadir `chmod +x /app/tolochameteo/tolochameteo` a las `build-commands` del manifiesto
  Flatpak, para que el binario sea ejecutable con independencia de los permisos del
  origen.
- Normalizar el permiso del bundle descargado en el job `flatpak` antes de construir,
  como defensa en profundidad.
- Verificar en local que un bundle sin bit de ejecución queda ejecutable tras aplicar
  la secuencia del manifiesto.

## Capabilities

No cambia el comportamiento de la app: es un arreglo del empaquetado y del workflow de
release. Se marca `skip_specs: true`.

## Impact

- `packaging/flatpak/com.izquierdojl.tolochameteo.json`.
- `.github/workflows/release.yml` (job `flatpak`).
- Sin cambios en código Dart, dependencias de la app ni datos.

## Fuera de alcance

- Republicar o reetiquetar la release existente; el arreglo entra en la próxima release.
- Cambiar los demás paquetes (`.deb`, `.rpm`, `tar.gz`, `.msi`).
- Firmar paquetes o publicar en repositorios.
- Cambiar el runtime, el layout o los permisos del sandbox.
