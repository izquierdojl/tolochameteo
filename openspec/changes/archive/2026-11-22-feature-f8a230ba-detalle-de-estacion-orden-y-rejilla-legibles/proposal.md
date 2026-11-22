# Proposal

## Why

El detalle de una estación se lee de abajo arriba: las tablas de «Últimas horas», «Días
recientes» y «Climatología validada» están ordenadas de más antiguo a más reciente, así
que el dato que importa queda al final. Además, las tarjetas de «Ahora en» miden 158 px
fijos; en un móvil de 360 dp el ancho útil es de unos 288 px y solo cabe una por fila,
desperdiciando media pantalla en ocho datos cortos.

## What Changes

- Mostrar las tres tablas de la estación de más reciente a más antiguo: «Últimas horas»,
  «Días recientes» y «Climatología validada».
- Mantener el orden ascendente en los datos y en el gráfico de temperatura y
  precipitación; solo cambia la presentación de las tablas.
- Calcular el periodo cubierto y el día más reciente sobre el conjunto completo, para que
  las etiquetas sigan siendo correctas al invertir las filas.
- Sustituir las tarjetas de «Ahora en» por una rejilla adaptable de al menos dos columnas
  en móvil y tres o cuatro en pantallas anchas, sin desbordar etiquetas ni valores.
- Añadir pruebas de widget del orden de las tablas y de la rejilla a 320 dp y 600 dp.

## Capabilities

### New Capabilities

<!-- Ninguna. -->

### Modified Capabilities

- `observacion-estaciones`: las tablas del detalle se leen de más reciente a más antiguo
  y los datos actuales se presentan en una rejilla adaptable de al menos dos columnas.

## Impact

- `lib/features/estaciones/ui/estaciones_pantalla.dart`: tabla de últimas horas, tarjeta
  «Ahora en» y rejilla de datos.
- `lib/features/estaciones/ui/widgets/tabla_resumen_reciente.dart` y
  `tabla_climatologia.dart`: orden de filas y cálculo del periodo.
- Posible widget público `RejillaDatosActuales` en
  `lib/features/estaciones/ui/widgets/` para poder probarlo aislado.
- `test/`: orden de las tres tablas, periodo cubierto y rejilla a 320/600 dp.
- Sin cambios en la API de AEMET, en `ObservacionRepositorio`, en
  `ObservacionController` ni en la caché.
- Afecta a todas las plataformas; el caso crítico es Android en vertical.

## Fuera de alcance

- Las tarjetas de Inicio y la previsión municipal; tienen sus propios changes.
- Cambiar el orden de los datos en el repositorio o en el controlador: `ultima` y el
  gráfico dependen del orden ascendente.
- Rediseñar el gráfico de temperatura y precipitación.
- Añadir o quitar columnas de las tablas diarias.
- El README, las capturas y la licencia MIT; van en el change de documentación.
