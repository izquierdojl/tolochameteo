# Proposal

## Why

La climatología validada de AEMET termina unos cuatro días antes de la fecha actual, así
que la tabla de los últimos días deja un hueco justo en los días que más se consultan.
AEMET publica además un resumen diario provisional de los últimos siete días en su web
(«Hoy y últimos días»), con temperatura media, mínima y máxima, precipitación, viento
máximo y racha. Mostrarlo antes que la tabla validada permite ver primero lo más
reciente sin esperar a la validación.

## What Changes

- Nuevo cliente para el resumen diario público de AEMET
  (`/es/api-eltiempo/udat/tablas-graficas/diario/9/{idema}`), sin clave y con la ruta
  `/aemet-eltiempo` que ya existe en el proxy para la web.
- Modelo y parser tolerante del XML (ISO-8859-15): siete días con `tmed`, `tmin`,
  `tmax`, precipitación diaria, `vmax` y `racha`; viento convertido a m/s.
- Carga en paralelo con la observación y la climatología, con caché y error separado:
  si el resumen provisional falla, la pantalla sigue mostrando el resto.
- Nuevo bloque «Días recientes (provisional)» **antes** de la tabla de climatología
  validada, con el periodo, la hora de actualización y la advertencia de que son datos
  provisionales.
- El bloque solo muestra los días posteriores al último día validado, sin duplicar
  fechas ni mezclar calidades.
- Documentación de la nueva fuente y de su carácter provisional en README y AGENTS.md.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `observacion-estaciones`: se añade el requisito de mostrar el resumen diario
  provisional de los días recientes, separado y antes de la climatología validada.

## Impact

- Nuevos: `lib/core/api/aemet_eltiempo_cliente.dart`,
  `lib/core/api/resumen_diario_parser.dart`, `lib/core/models/resumen_diario.dart`,
  `lib/features/estaciones/ui/widgets/tabla_resumen_reciente.dart` y
  `lib/features/estaciones/ui/widgets/seccion_climatologia.dart`.
- Modificados: `lib/core/repositorios/observacion_repositorio.dart`,
  `lib/features/estaciones/ui/observacion_controller.dart`,
  `lib/features/estaciones/ui/estaciones_pantalla.dart`, `lib/core/utilidades/formato.dart`,
  `lib/main.dart`, README y AGENTS.md.
- Reutiliza `http`, `xml` y la ruta `/aemet-eltiempo` del proxy; no añade dependencias.
- La fuente no necesita clave y no envía datos del usuario. La estación sigue
  requiriendo clave o servidor para abrirse, como hasta ahora.
- Afecta por igual a Android, iOS, Linux, Windows y web/Docker.
- Se apoya en el change de aclaración del retraso para el periodo y el aviso de la
  tabla validada; conviene aplicarlo después.

## Fuera de alcance

- Sustituir la climatología validada por el resumen provisional.
- Rellenar los días recientes agregando la observación horaria.
- Usar redes autonómicas, Meteoclimatic u otras fuentes de terceros.
- Cambiar el límite de siete días validados o descargar series históricas.
- Permitir abrir estaciones sin clave.
