# Proposal

## Why

El README empieza bien para quien quiere conocer la app, pero a partir de «Servidor
central» se convierte en documentación técnica: proxy, VPS, builds, workflows y OpenSpec.
Además no tiene capturas y el repositorio no declara licencia. Quien llega desde una
release no necesita esa pared de detalles; necesita ver qué hace la app, cómo instalarla
y dónde está la información técnica si le interesa.

## What Changes

- Añadir una licencia **MIT** al repositorio y reflejarla en el README, en el campo
  `License` del paquete RPM y en la pantalla «Acerca de».
- Reescribir el README con un tono de producto: qué es TolochaMeteo, capturas, funciones
  principales, instalación por plataforma, clave de AEMET, privacidad, atribución y
  licencia. Los detalles técnicos pasan a `docs/`.
- Crear `docs/README.md` como índice y repartir el contenido técnico en
  `docs/arquitectura.md`, `docs/desarrollo.md`, `docs/openspec.md`, `docs/ci-cd.md`,
  `docs/servidor-central.md` y `docs/datos.md`.
- Añadir capturas de ejemplo en `docs/capturas/` (Inicio, Previsión 7 días, Previsión
  48 horas, Estación y Mapa), tomadas de la UI final con datos de ejemplo y sin mostrar
  claves ni tokens.
- Enlazar desde el README a la documentación técnica y a las guías existentes
  `deploy/VPS.md` y `packaging/README.md`, sin duplicarlas.
- Verificar enlaces relativos, formato, `flutter analyze` y `flutter test`.

## Capabilities

### New Capabilities

<!-- Ninguna: es un change de documentación, sin cambio de comportamiento. -->

### Modified Capabilities

<!-- Ninguna: no cambian requisitos de comportamiento. -->

El change declara `skip_specs: true` en `.openspec.yaml` porque no introduce ni modifica
comportamiento observable de la app; solo documentación, licencia y capturas.

## Impact

- `README.md`: reescritura y capturas.
- `docs/`: nuevos documentos e índice.
- `docs/capturas/`: imágenes PNG de ejemplo.
- `LICENSE`: nuevo archivo MIT.
- `packaging/linux/tolochameteo.spec`: `License: MIT`.
- `lib/features/configuracion/ui/acerca_de_pantalla.dart`: entrada de licencia MIT.
- Sin cambios en la API de AEMET, en la lógica de la app ni en las dependencias.
- Depende de que los changes `inicio-visual`, `prevision-visual` y
  `detalle-de-estacion` estén aplicados para que las capturas muestren la UI final.

## Fuera de alcance

- Cambiar el comportamiento o el diseño de la app; eso ya está en los otros changes.
- Mover o reescribir `deploy/VPS.md` y `packaging/README.md`; solo se enlazan.
- Publicar en App Store, Play Store o F-Droid.
- Traducir la documentación a otros idiomas.
- Capturas de todas las pantallas y de todos los temas; se eligen las cinco más
  representativas.
- Añadir una página web de producto o un dominio nuevo.
