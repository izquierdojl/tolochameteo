# Tasks

## 1. Modelo y parsers

- [x] 1.1 Añadir `MuestraTemperatura` y los campos `temperaturasHora` y
  `sensacionesHora` a `DiaPrevision`, y leer `temperatura.dato` y `sensTermica.dato` en
  `prevision_parser.dart`; verificar con tests del fixture JSON con y sin muestras.
- [x] 1.2 Leer los hijos `<dato hora="...">` de `<temperatura>` y `<sens_termica>` en
  `prevision_xml_parser.dart`; verificar con tests del fixture XML con y sin muestras y
  con valores vacíos.

## 2. Periodos y tarjeta de día

- [x] 2.1 Crear la función pura `periodosVisibles(DiaPrevision)` que combine cielo,
  probabilidad, viento, racha y cota de nieve por periodo, prefiera `00-12`/`12-24` y
  caiga a `00-24`; verificar con tests de periodos completos, incompletos y duplicados.
- [x] 2.2 Añadir a `TarjetaDia` la franja compacta de temperatura de 06/12/18/24 con el
  icono del bloque y omitirla si no hay muestras; verificar con widget tests de cuatro
  muestras, muestras parciales y ninguna muestra.
- [x] 2.3 Sustituir el detalle de periodos por filas visuales con icono, descripción,
  probabilidad, viento con flecha y racha, usando `EscenaCielo` y `FlechaViento`;
  verificar con widget tests de descripción larga, viento ausente y ancho de 320 dp.
- [x] 2.4 Reorganizar el desplegable «Más datos» para humedad, UV y cota de nieve y
  eliminar el uso de `DatoLinea` con valores largos; verificar que la tarjeta no
  desborda y que los campos ausentes muestran «—».

## 3. Tabla de 48 horas

- [x] 3.1 Reescribir `TablaHoras` con cabecera única, bandas de día a todo el ancho y
  filas de ancho fijo, sin la columna «Día»; verificar con widget tests de dos días,
  banda de cambio de día, 00:00 y desplazamiento horizontal.
- [x] 3.2 Integrar la nueva tabla en `_ContenidoHorario` y actualizar las pruebas
  existentes de la cabecera de días y del orden de las horas; verificar que la tabla
  sigue mostrando todas las columnas.

## 4. Verificación

- [x] 4.1 Ejecutar `dart format .`, `flutter analyze` y `flutter test` y comprobar que
  todo queda en verde.
- [x] 4.2 Probar en el emulador Android y en Linux, en tema claro y oscuro, siete días y
  48 horas: sin overflow, con la franja de temperatura y con las bandas de día visibles.

## Workflow follow-up

- Archivar el change después de la revisión y del commit en `dev`.
- Crear el change `detalle-de-estacion` al archivar este.
