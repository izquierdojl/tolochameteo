# Tasks

## 1. Licencia MIT

- [x] 1.1 Crear `LICENSE` con el texto MIT estándar y `Copyright (c) 2026 Izquierdo JL`,
  cambiar `License:` a `MIT` en `packaging/linux/tolochameteo.spec` y verificar con
  `grep` que no queda `Proprietary`.
- [x] 1.2 Añadir al README la insignia y la sección de licencia, y una entrada «Licencia
  MIT» en `acerca_de_pantalla.dart`; verificar con `flutter analyze` y `flutter test`.

## 2. README y documentación

- [x] 2.1 Crear `docs/README.md` como índice y los documentos `arquitectura.md`,
  `desarrollo.md`, `openspec.md`, `ci-cd.md`, `servidor-central.md` y `datos.md`, moviendo
  el contenido técnico del README y enlazando `deploy/VPS.md` y `packaging/README.md`;
  verificar que todos los enlaces relativos existen.
- [x] 2.2 Reescribir el README con el enfoque de producto: presentación, capturas,
  funciones, instalación, clave de AEMET, privacidad, atribución, licencia y enlaces a
  `docs/`; verificar que no queda contenido técnico duplicado y que los enlaces
  resuelven.

## 3. Capturas

- [x] 3.1 Preparar favoritos de ejemplo en el emulador Android y capturar Inicio,
  Previsión 7 días, Previsión 48 horas, Detalle de estación y Mapa; verificar que la UI
  es la final y que no aparece ninguna clave, token ni dato privado.
- [x] 3.2 Reducir y optimizar las capturas, guardarlas en `docs/capturas/` y añadirlas
  a la tabla del README; verificar rutas, tamaño razonable y que el README renderiza las
  imágenes.

## 4. Verificación

- [x] 4.1 Ejecutar `npm run verify`, `bash scripts/check_changes.sh` y una comprobación
  de enlaces relativos del README y de `docs/`; corregir lo que falle.
- [x] 4.2 Hacer una lectura completa del README y de los documentos técnicos, comprobar
  la atribución de AEMET, OpenStreetMap y RainViewer y confirmar que la licencia MIT no
  se atribuye a los datos de terceros.

## Workflow follow-up

- Archivar el change después de la revisión y del commit en `dev`.
- Preparar la release con `prepare-release.yml` cuando la UI y la documentación estén
  cerradas.
