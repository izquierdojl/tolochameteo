# Proposal

## Why

La app ya muestra previsión, observación y radar, pero los avisos oficiales de AEMET
solo están accesibles como enlace externo. Un aviso amarillo, naranja o rojo es
información de seguridad: debería verse al abrir la app y estar referido a los
municipios y estaciones que la persona tiene como favoritos, sin obligarla a buscar en
la web de AEMET ni a interpretar un mapa nacional.

AEMET publica estos avisos como CAP 1.2 en un feed público que no requiere clave. Eso
permite que la funcionalidad esté disponible desde el primer arranque y que el filtrado
por favoritos se haga en el dispositivo, sin enviar los favoritos a ningún servidor.

## What Changes

- Incorporar el feed público Atom de avisos de AEMET (`CAP_AFAE_ATOM.xml`) y los XML
  CAP enlazados, sin clave de AEMET.
- Parsear nivel (`amarillo`, `naranja`, `rojo`), fenómeno, zona, probabilidad, vigencia,
  descripción, instrucción y polígonos de la zona.
- Filtrar los avisos por los favoritos: un favorito está **afectado** si su coordenada
  cae dentro del polígono de la zona y **cerca** si queda a menos de un radio
  configurable (15 km por defecto). Los municipios usan su centro; las estaciones, su
  coordenada.
- Deduplicar por zona, fenómeno y periodo; mostrar por separado los avisos activos y los
  próximos; descartar los verdes y los caducados.
- Añadir la sección **Avisos** al menú, con badge de avisos que afectan a favoritos,
  lista por nivel y detalle con descripción, instrucción, favoritos afectados, enlace a
  AEMET y atribución.
- Añadir un resumen de avisos en Inicio cuando haya avisos que afecten a favoritos.
- Cubrir estados de carga, error, sin favoritos, sin avisos y “no se pudo consultar”,
  sin confundir un error de red con ausencia de avisos.
- Añadir la ruta pública `/aemet-avisos/` al proxy y a los despliegues web, sin clave ni
  token, para evitar el bloqueo CORS de AEMET en el navegador.
- Añadir pruebas de parser, geometría, controlador y widgets, y actualizar
  documentación, atribuciones y la constitución del proyecto.

## Capabilities

### New Capabilities

- `avisos-meteorologicos`: avisos oficiales de AEMET (CAP) filtrados por los favoritos,
  con nivel, zona, vigencia y detalle; incluye la sección Avisos, el resumen en Inicio y
  el acceso al mapa oficial.

### Modified Capabilities

_(ninguna: el banner de Inicio forma parte de la nueva capacidad de avisos y la ruta del
proxy es un detalle de despliegue de la misma funcionalidad)_

## Impact

- `lib/core/api/`: cliente y parser de avisos CAP.
- `lib/core/models/`: modelo de aviso, zona y favorito afectado.
- `lib/core/servicios/`: geometría de polígonos y distancias.
- `lib/features/avisos/`: repositorio, controlador y pantallas.
- `lib/app/shell/`: nueva sección y badge.
- `lib/features/inicio/`: resumen de avisos.
- `lib/app/theme/`: colores de nivel de aviso.
- `server/proxy.mjs`, `Dockerfile`, `deploy/nginx.conf`, `deploy/apache-meteo.conf` y
  `deploy/VPS.md`: ruta pública `/aemet-avisos/`.
- `test/`: fixtures de feed y CAP, pruebas de geometría, controlador y widgets.
- `AGENTS.md`, `openspec/config.yaml` y `README.md`: fuente CAP, atribución y alcance.
- Afecta a Android, iOS, Linux, Windows y web/Docker. La sección funciona sin clave y
  sin mapas; solo requiere conexión para consultar los avisos.

## Fuera de alcance

- Notificaciones del sistema y comprobación en segundo plano; se harán en el change
  `notificaciones-de-avisos`.
- Push, FCM, correo, SMS o cualquier backend que vigile avisos por el usuario.
- Historial o archivo CAP, avisos de otros países y avisos para toda España sin
  favoritos.
- Mapas dentro del detalle del aviso.
- Cambiar el modelo de favoritos, la clave de AEMET o el modo servidor.
- Sustituir los canales oficiales de emergencia o prometer entrega inmediata.
