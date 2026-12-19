# Tasks

## 1. Agrupación y resumen por franjas

- [x] 1.1 Crear la función pura de agrupación en franjas y su resumen (cielo, mín/máx, precipitación acumulada, racha máxima) y verificar con tests unitarios de franja completa, parcial, sin datos y cambio de día
- [x] 1.2 Definir la constante de umbral de ancho compacto (600 dp) en un lugar compartido de `lib/core` y verificar que `flutter analyze` pasa

## 2. Vista compacta

- [x] 2.1 Crear los widgets de franja plegable y hora compacta con detalle desplegable y verificar con widget tests de plegado, desplegado y campos sin valor a 320 dp sin desbordes
- [x] 2.2 Integrar `LayoutBuilder` en `TablaHoras`: compacta por debajo del umbral y tabla completa por encima, y verificar que `test/tabla_horas_test.dart` sigue en verde y que a 320 dp no hay scroll horizontal
- [x] 2.3 Compactar la cabecera (título y días en una línea, nota en control de información) y verificar con test que la nota es accesible sin ocupar línea fija

## 3. Cierre

- [ ] 3.1 Actualizar `openspec/specs` al archivar y comprobar `bash scripts/check_changes.sh`
- [ ] 3.2 Ejecutar `npm run verify` (format, analyze y test) en verde y probar manualmente en emulador a 360 dp y en escritorio
