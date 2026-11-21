# Design

## API

- `AemetCliente.observacionEstacion(idema)` sigue el sobre de dos pasos y devuelve una
  lista horaria de las últimas 12 h.
- `AemetCliente.climatologiaDiaria(idema, desde, hasta)` consulta
  `/valores/climatologicos/diarios/...` con fechas `UTC`; la app pide los últimos días y
  recorta a los 7 más recientes.
- Sin clave se lanza `AemetError.sinClave` antes de hacer red.

## Modelos

- `Observacion` normaliza `ta`, `tamin`, `tamax`, `tpr`, `hr`, `pres`, `pres_nmar`,
  `vv`, `dv`, `vmax`, `prec`, `nieve`, `vis` y `tsol`.
- `ObservacionDiaria` normaliza `tmed`, `tmin`, `tmax`, `prec`, `velmedia`, `racha`,
  `hrMedia`/`hrMax`/`hrMin`, `sol`, `presMax`/`presMin`; acepta coma decimal, «Ip»,
  «Acum» y valores vacíos.

## Repositorio

- Caché de 5 minutos para observación y 30 para climatología.
- Orden ascendente por fecha; la UI usa la última como «Ahora».
- Si la climatología falla pero la observación funciona, se muestra la observación y un
  aviso, sin tumbar la pantalla.

## UI

- Cabecera con indicativo, altitud, provincia y estrella de favorito.
- «Ahora» con temperatura grande, sensación, humedad, viento, racha, precipitación,
  nieve, presión, visibilidad e insolación.
- Gráfico de temperatura/precipitación de las últimas horas y tabla con hora, temp,
  sensación, humedad, precipitación, viento y racha.
- Tabla de los últimos días con media, mínima, máxima, precipitación, viento medio y
  racha.
- Sin clave: `EstadoVacio` con acción a Ajustes; error: `EstadoError` con reintento.

## Verificación

- Tests de parsers de observación con fixtures (pendiente de añadir fixture diario).
- Builds y análisis; la clave real se prueba manualmente.
