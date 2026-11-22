# Proposal

## Why

Inicio es la primera pantalla que se abre y debe resolver una pregunta en segundos:
¿qué tiempo hace en mis municipios y qué acaba de medir mi estación? Hoy las tarjetas
son principalmente texto: el icono del cielo mide 36 px, la temperatura va en
`bodySmall` y el viento se lee como una cadena. En un móvil, la información importante
no destaca y el vistazo rápido se pierde entre líneas.

## What Changes

- Rediseñar la tarjeta de municipio favorito para que la temperatura y la situación del
  cielo sean el centro: temperatura máxima y mínima grandes, escena visual del cielo,
  probabilidad de precipitación y viento con flecha orientada y velocidad.
- Rediseñar la tarjeta de estación favorita con la temperatura como protagonista,
  sensación, humedad, viento con flecha y velocidad, racha y hora del último dato.
  La estación no mostrará un estado del cielo inventado: AEMET no lo publica en la
  observación. Si hay precipitación o nieve medidas, se indicarán con su icono.
- Introducir dos widgets reutilizables: `EscenaCielo` (sol, nube, lluvia, nieve,
  tormenta, niebla y noche, con los colores del tema) y `FlechaViento` (flecha girada
  según la dirección y texto de dirección/velocidad).
- Mejorar la lectura en pantallas anchas con una rejilla de tarjetas de una o dos
  columnas, sin cambiar el comportamiento en móvil.
- Mantener los estados actuales de carga, error, sin clave de AEMET y sin favoritos,
  adaptados al nuevo diseño.
- Añadir pruebas de widget de las tarjetas, de la escena del cielo y de la orientación
  de la flecha de viento.

## Capabilities

### New Capabilities

- `inicio`: resumen visual de los municipios y estaciones favoritos, pensado para
  consultar la previsión y el último registro de un vistazo, con estados de carga,
  error y sin clave.

### Modified Capabilities

<!-- Ninguna: la capacidad `inicio` no existía como spec y no se cambian requisitos de
     otras capacidades. -->

## Impact

- `lib/features/inicio/ui/inicio_pantalla.dart`: tarjetas de municipio y estación.
- `lib/core/widgets/`: nuevos `EscenaCielo` y `FlechaViento` (o nombres equivalentes).
- `lib/core/utilidades/iconos_meteo.dart`: clasificación visual de la situación del
  cielo y conversión de rumbo a grados para la flecha.
- `test/`: pruebas de widget y de la utilidad de dirección del viento.
- Sin cambios en la API de AEMET, en la persistencia de favoritos ni en el proxy.
- Afecta a Android, iOS, Linux, Windows y web/Docker; el diseño debe verse bien en
  móvil y en escritorio.

## Fuera de alcance

- El rediseño de las tarjetas de previsión diaria y de la tabla de 48 horas; se hará en
  el change `prevision-visual`.
- El orden y la rejilla del detalle de estación; se hará en el change
  `detalle-de-estacion`.
- Las capturas del README, la licencia MIT y la reorganización de la documentación; se
  harán en el change `readme-capturas-licencia`.
- Ilustraciones SVG a medida o assets nuevos: la escena se compone con iconos y colores
  del tema.
- Cambiar las fuentes de datos, añadir telemetría o mover los favoritos fuera del
  dispositivo.
