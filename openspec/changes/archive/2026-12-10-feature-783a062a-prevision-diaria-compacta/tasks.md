# Tasks

## 1. Rango térmico semanal

- [x] 1.1 Crear `lib/features/prevision/ui/widgets/rango_termico_semanal.dart` con
  `RangoTermico`, `rangoTermicoSemanal` y `BarraRangoTermico`, usando los colores
  `tempMin`/`tempMax` del tema y una etiqueta de semántica; verificar con
  `test/rango_termico_test.dart` (rango, valores nulos y rango degenerado) y
  `flutter analyze`.

## 2. Tarjeta compacta y detalle

- [x] 2.1 Convertir `TarjetaDia` en una `Card` con `ExpansionTile`: resumen en
  una sola línea con título y fecha a la izquierda y, alineados a la derecha,
  probabilidad, flecha de dirección y velocidad del viento, máxima/mínima y
  escena de 34 px en ese orden, con barra semanal debajo y plegado por defecto;
  verificar con `test/tarjeta_dia_test.dart` (resumen visible, viento sin rumbo
  ni unidad, detalle oculto, barra visible/oculta y ancho estrecho) y
  `flutter analyze`.
- [x] 2.2 Mover al detalle la descripción, los periodos, las muestras de 6 h y los
  datos adicionales; eliminar `_PildorasResumen` y el `ExpansionTile` de «Más
  datos» para que humedad, UV, sensación y cota no se repitan; verificar con tests
  de widget de secciones y duplicados y `flutter test test/tarjeta_dia_test.dart`.
- [x] 2.3 Resaltar Hoy con borde y título primarios y cubrir textos largos, sin
  periodos, sin muestras y sin máxima/mínima a 320 px; verificar con tests de
  widget sin excepciones de overflow y `flutter test test/tarjeta_dia_test.dart`.
- [x] 2.4 Actualizar `docs/capturas/prevision-7-dias.png` y
  `docs/capturas/prevision-periodos.png` sin la tarjeta de identidad y con el
  viento en el resumen; verificar que el README muestra las capturas nuevas y que
  la app se ve sin desbordamientos en Android.

## 3. Pie de fuente y actualización

- [x] 3.1 Crear `lib/features/prevision/ui/widgets/pie_prevision.dart` con la
  fuente y la actualización, ocultándose sin datos; verificar con
  `test/pie_prevision_test.dart` y `flutter analyze`.
- [x] 3.2 Quitar la tarjeta de identidad de `prevision_pantalla.dart`, eliminar
  `cabecera_prevision.dart` y su test, y añadir el pie al final del listado con la
  previsión de la pestaña activa; verificar con `test/prevision_pantalla_test.dart`
  (siete tarjetas, pie y estados de carga/error sin identidad) y `flutter test`.

## 4. Integración y verificación

- [x] 4.1 Calcular el rango semanal una vez en `_ContenidoDiario` y pasarlo a las
  tarjetas; verificar que las siete tarjetas comparten el mismo rango y que la
  lista mantiene los estados de carga, error y vacío con tests y `flutter analyze`.
- [x] 4.2 Ejecutar `npm run verify` y confirmar que
  `check_openspec_config.sh`, `check_changes.sh`, `dart format`, `flutter analyze`
  y `flutter test` terminan en verde; incluye el fixture CAP de avisos actualizado
  a 2035.
- [x] 4.3 Validar el change con
  `openspec validate feature-783a062a-prevision-diaria-compacta --type change --strict`
  y confirmar que no hay avisos.

## Workflow follow-up

- Commitear el change en `dev` con un mensaje convencional en español.
- Archivar el change tras la revisión y la fusión, comprobando antes `git status`.
