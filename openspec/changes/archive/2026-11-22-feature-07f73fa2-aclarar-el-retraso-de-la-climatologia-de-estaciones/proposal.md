# Proposal

## Why

Al consultar una estación, la tabla «Últimos días» puede terminar varios días antes de
la fecha actual (por ejemplo, del jueves 12 al miércoles 18 un día 22). AEMET documenta
que las climatologías diarias validadas se publican con un retraso de aproximadamente
cuatro días, así que la app está mostrando los últimos datos disponibles; sin embargo,
la interfaz solo dice «pueden llegar con unos días de retraso» y no indica qué periodo
cubre ni hasta qué fecha hay datos, lo que hace pensar en un fallo de formato o de
descarga.

## What Changes

- Mostrar de forma explícita el periodo cubierto por la tabla de climatología («Del
  jueves 12 al miércoles 18 de noviembre»).
- Añadir un aviso claro, solo cuando el último día disponible no sea ayer, de que AEMET
  publica estos datos validados con unos cuatro días de retraso y que los días más
  recientes todavía no están validados.
- Centralizar el retraso documentado de AEMET (cuatro días) en el repositorio y usar esa
  referencia para calcular la ventana de consulta, manteniendo el recorte a los siete
  días más recientes.
- Cubrir con tests la ventana de consulta del repositorio y los textos de periodo y aviso.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `observacion-estaciones`: el requisito de climatología diaria de los últimos días pasa
  a exigir que la UI muestre el periodo cubierto y explique el retraso documentado de
  AEMET cuando falten los días más recientes.

## Impact

- `lib/core/repositorios/observacion_repositorio.dart` (ventana de consulta y constante
  del retraso).
- `lib/features/estaciones/ui/estaciones_pantalla.dart` (cabecera y aviso de la tabla de
  climatología).
- `lib/core/utilidades/formato.dart` (formato de rangos de fechas).
- Tests nuevos en `test/`. Sin cambios en la API, en las dependencias ni en la
  privacidad: la clave sigue siendo local o del servidor familiar.
- Afecta por igual a Android, iOS, Linux, Windows y web/Docker.

## Fuera de alcance

- Rellenar los días pendientes con observación horaria u otra fuente.
- Cambiar el número de días de climatología mostrados (siete).
- Descargar series históricas largas o exportar datos.
- Modificar los parsers de AEMET, que ya toleran comas, «Ip», «Acum» y campos vacíos.
