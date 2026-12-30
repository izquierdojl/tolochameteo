# Proposal

Tipo de change: `feature` (declarado en `meta.yaml`). Plataformas: todas (Android, iOS,
Linux, Windows y web/Docker), con el mismo comportamiento.

## Why

Inicio resume el día completo de cada municipio favorito, pero no dice qué tiempo toca
en este momento: hay que abrir Previsión, cambiar a «48 horas» y buscar la hora actual.

## What Changes

- Sección «Ahora» en Inicio, siempre en el mismo sitio: después del resumen de avisos y
  antes de las tarjetas. Se desplaza con el resto de la pantalla.
- Muestra la previsión de la hora actual del municipio principal: cielo, temperatura,
  sensación, precipitación, viento, racha y humedad. Se identifica como previsión, no
  como medición.
- Concepto nuevo de **municipio principal**: por defecto, el primer municipio favorito.
  Con dos o más, se cambia con una chincheta en su tarjeta y se recuerda en el
  dispositivo.
- La sección se actualiza al recargar, al volver a Inicio y al reanudar la app. Al
  pulsarla se abre la previsión del municipio.
- Funciona sin clave de AEMET mediante el XML público.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `inicio`: nueva sección «Ahora», con sus datos, estados, actualización y acceso al
  detalle.
- `favoritos-configuracion`: elección y persistencia del municipio principal.

## Fuera de alcance

- Datos medidos por estaciones dentro de «Ahora».
- Usar la ubicación para elegir el municipio.
- Anclar la sección mientras se desplaza la pantalla.
- Reordenar favoritos o cambiar el municipio que abre Previsión por defecto.
- Actualización periódica con la pantalla abierta y sin interacción, widgets del sistema
  y notificaciones.
- Guardar previsiones para consultarlas sin conexión.

## Impact

- **Código**: favoritos (repositorio y controlador), Inicio (controlador, pantalla,
  tarjeta de municipio y widget nuevo), shell y una utilidad para la hora oficial.
- **Red**: una consulta horaria más por carga de Inicio, solo del municipio principal y
  con la caché de 10 minutos existente. Sin conexión, la sección lo explica.
- **Privacidad**: el municipio principal se guarda solo en el dispositivo.
- **Dependencias**: ninguna nueva.
- **Documentación**: `AGENTS.md` §12.
