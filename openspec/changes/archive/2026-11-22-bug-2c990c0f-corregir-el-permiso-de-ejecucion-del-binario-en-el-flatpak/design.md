# Design

## Context

`release.yml` compila el bundle Linux en el job `linux` y lo sube como artefacto
`linux-bundle`. El job `flatpak` lo descarga en `packaging/flatpak/bundle` y construye
el paquete con `flatpak-builder`. Los artefactos de GitHub Actions se empaquetan como
zip y al descargarlos todos los archivos quedan con modo `0644` y los directorios con
`0755`; el bit de ejecución del binario de Flutter se pierde.

El manifiesto copia el contenido con `cp -r` (que conserva los modos que encuentra) e
instala el wrapper con `install -Dm755`. Por eso el lanzador `/app/bin/tolochameteo`
es ejecutable, pero `/app/tolochameteo/tolochameteo` no, y el `exec` del wrapper falla
con `Permiso denegado`.

## Goals / Non-Goals

**Goals:**

- Garantizar que el binario principal del Flatpak sea ejecutable.
- Evitar que el fallo dependa de cómo se obtiene el bundle (artefacto, copia local o
  build manual).

**Non-Goals:**

- Cambiar el layout de instalación, el runtime GNOME o los permisos del sandbox.
- Alterar el comportamiento de la app o de los demás paquetes.
- Añadir dependencias nuevas al workflow.

## Decisions

1. **`chmod +x` en el manifiesto Flatpak.**
   - Se añade `chmod +x /app/tolochameteo/tolochameteo` justo después de `cp -r .`.
   - El manifiesto queda autosuficiente: el arreglo se aplica también en builds locales
     o si en el futuro cambia la forma de preparar el bundle.
   - Alternativa descartada: confiar solo en el `chmod` del workflow; un build manual
     del manifiesto seguiría produciendo un paquete roto.

2. **Normalizar permisos en el job `flatpak`.**
   - Tras mover el bundle descargado, el workflow ejecuta
     `chmod +x packaging/flatpak/bundle/tolochameteo`.
   - Sirve de defensa en profundidad y hace explícita la pérdida de permisos de los
     artefactos.
   - Alternativa descartada: comprimir y descomprimir el bundle con un `tar` propio para
     conservar modos; añade pasos y no es necesario con el `chmod` del manifiesto.

3. **Verificación local sin `flatpak-builder`.**
   - Se simula la descarga del artefacto copiando el bundle y quitando el bit de
     ejecución (`chmod 0644`), y se aplica la secuencia de comandos del manifiesto sobre
     una raíz temporal.
   - Se valida además el JSON del manifiesto y el YAML del workflow, y se ejecuta
     `npm run verify`.

## Risks / Trade-offs

- **Nombre del binario cambiado** → el `chmod` fallaría y el build se detendría antes
  de publicar un Flatpak inútil; es el comportamiento deseado.
- **Bundle incompleto** → `cp -r` y `chmod` fallan igualmente; el job no publica un
  paquete roto.
- **Artefactos ya publicados** → la release existente sigue rota; se corrige en la
  próxima release y, mientras tanto, el usuario puede dar permiso de ejecución al
  despliegue instalado o usar el `tar.gz`/`.deb`.

## Migration Plan

Sin migración de datos ni cambios de app. El arreglo se publica con la siguiente
release; después basta con reinstalar el `.flatpak`. Para la instalación actual se
puede ejecutar `sudo chmod +x` sobre el binario desplegado o instalar otro formato de
la misma release.
