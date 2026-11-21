# Proposal

## Why

Las tablas y gráficos no muestran dónde llueve. Un mapa de radar sobre España permite
entender la situación en segundos. AEMET publica composiciones de radar y mapas
oficiales; RainViewer ofrece teselas globales animadas. La app debe combinar ambos sin
convertir los mapas en una dependencia obligatoria.

## What Changes

- Pantalla de mapas con OpenStreetMap como base y atribución visible.
- Radar global animado de RainViewer: manifiesto, fotogramas de las últimas 2 h,
  reproducción/pausa, selector y hora.
- Radar de AEMET: composición nacional (Península/Baleares) superpuesta al mapa, con
  fotogramas de las últimas horas y bounds georreferenciados; sin clave.
- Selector de fuente (RainViewer/AEMET/sin radar), visibilidad y recarga.
- Acceso a los mapas oficiales de AEMET (radar, satélite, rayos, mapas y avisos).
- Aviso de que los mapas necesitan conexión y de que el resto de la app funciona sin
  ellos.
- Proxy nginx de solo lectura en la imagen Docker para evitar CORS de AEMET.

## Capabilities

### New Capabilities

- `mapas-meteorologicos`: mapa base, radar animado de RainViewer, radar de AEMET,
  atribución, controles y enlaces oficiales.

### Modified Capabilities

_(ninguna)_

## Impact

- `lib/core/servicios/radar.dart`, `lib/features/mapas`.
- `flutter_map`, `latlong2` y `url_launcher`; red para teselas/radares.
- Docker/nginx: nuevas rutas `/aemet-eltiempo` y proxy de lectura.
- Atribución OSM/RainViewer/AEMET en el mapa y en Acerca de.

## Fuera de alcance

- Mapas offline o descarga masiva de teselas.
- Satélite/rayos embebidos como capa animada (se enlazan).
- Avisos CAP superpuestos.
- Edición o dibujo sobre el mapa.
