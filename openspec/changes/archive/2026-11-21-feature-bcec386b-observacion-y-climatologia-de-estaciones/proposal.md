# Proposal

## Why

La previsión no basta: muchas personas quieren saber qué ha medido realmente la estación
más cercana. AEMET publica observación horaria de las últimas horas y climatología diaria
validada; la app debe mostrarla de forma clara y explicar que hace falta la clave
gratuita de OpenData.

## What Changes

- Cliente `ObservacionRepositorio` sobre AEMET OpenData para observación de una estación
  (últimas 12 h) y climatología diaria (últimos días).
- Modelos tolerantes para observación actual y valores diarios (temperaturas, humedad,
  presión, viento, rachas, precipitación, nieve, visibilidad, insolación).
- Pantalla de estación con cabecera (nombre, provincia, altitud, indicativo), tarjeta
  «Ahora», gráfico de las últimas horas, tabla horaria y tabla de los últimos días.
- Selector de estaciones favoritas y navegación desde Explorar/Inicio.
- Estado sin clave con explicación y enlace a Ajustes; estados de carga, error y sin
  datos.

## Capabilities

### New Capabilities

- `observacion-estaciones`: observación actual y climatología diaria de estaciones de
  AEMET con clave OpenData.

### Modified Capabilities

- `favoritos-configuracion`: las estaciones se pueden guardar y abrir desde Inicio.
- `exploracion-catalogos`: los resultados de estaciones navegan al detalle.

## Impact

- `lib/core/models/observacion.dart`, `lib/core/repositorios/observacion_repositorio.dart`,
  `lib/features/estaciones`.
- Uso de la clave configurada; sin clave no se llama a AEMET y se muestra onboarding.
- Atribución AEMET y fecha de actualización visibles.

## Fuera de alcance

- Series históricas largas o descarga de datos.
- Estaciones de redes autonómicas (MeteoCat, MeteoGalicia, etc.).
- Mapas de estaciones en tiempo real.
