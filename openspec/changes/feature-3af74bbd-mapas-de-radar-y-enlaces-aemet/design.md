# Design

## Fuentes

- **OpenStreetMap**: tesela XYZ `https://tile.openstreetmap.org/{z}/{x}/{y}.png`, con
  `userAgentPackageName` y `RichAttributionWidget`.
- **RainViewer**: `https://api.rainviewer.com/public/weather-maps.json` devuelve host y
  fotogramas de las últimas 2 h; la plantilla es
  `{host}{path}/256/{z}/{x}/{y}/2/1_1.png`. Se limita el zoom nativo a 7.
- **AEMET**: endpoints públicos de la web
  (`/es/api-eltiempo/radar/timeline/compo/PB`,
  `/radar/imagen-radar/compo/{fichero}` y `/radar/bounds-radar/compo/{fichero}`). La
  composición es un PNG georreferenciado; se superpone con `OverlayImageLayer` y bounds
  calculados desde la respuesta. No requiere clave.
- La imagen de AEMET se sirve a través del proxy `/aemet-eltiempo` en web/Docker.

## Controlador

- `MapasController` mantiene fuente, fotogramas, índice, reproducción, visibilidad,
  errores y bounds. Carga ambas fuentes en paralelo; si una falla, la otra sigue.
- Animación con bucle de 700 ms y contador de generación para no duplicar temporizadores.
- El slider y los botones anterior/siguiente actualizan el índice; la reproducción se
  detiene al cambiar de fuente.
- AEMET bounds se piden una sola vez por composición y se cachean 6 h.

## UI

- Mapa a pantalla completa con `FlutterMap`, zoom inicial España y rotación desactivada.
- Tarjeta de controles con chips RainViewer/AEMET/Sin radar, play/pausa, slider, hora,
  visibilidad, recarga, «Mapas AEMET» y «Mi ubicación».
- Atribución visible OSM/RainViewer/AEMET; aviso de conexión; estado vacío si no hay
  radar.
- Bottom sheet con enlaces a radar, satélite, rayos, mapas y avisos de AEMET.

## Verificación

- Builds web/Docker; proxy probado con XML, timeline e imagen PNG de AEMET.
- Prueba manual de reproducción y cambio de fuente.
