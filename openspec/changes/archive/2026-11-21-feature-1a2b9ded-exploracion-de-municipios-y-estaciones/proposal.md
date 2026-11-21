# Proposal

## Why

Con 8.132 municipios y 947 estaciones, una lista plana no es usable. El usuario necesita
encontrar su municipio o estación por nombre, filtrar por provincia o comunidad autónoma
y, cuando concede el permiso, ordenar por cercanía. La búsqueda debe funcionar aunque la
API de AEMET no esté disponible.

## What Changes

- Catálogo local de municipios con código INE, nombre, provincia, comunidad y
  coordenadas (INE/IGN).
- Catálogo local de estaciones con indicativo, nombre, provincia, comunidad, altitud y
  coordenadas (inventario de AEMET).
- Pantalla **Explorar** con pestañas Municipios/Estaciones, búsqueda sin acentos,
  filtros encadenados de comunidad y provincia, y botón «Cerca de mí».
- Orden por distancia (Haversine) cuando hay ubicación; distancia mostrada en cada
  resultado.
- Alta/baja de favoritos desde los resultados y navegación al detalle.
- Script reproducible `scripts/generate_catalogs.py` y assets versionados.

## Capabilities

### New Capabilities

- `exploracion-catalogos`: catálogos locales y búsqueda de municipios/estaciones por
  texto, provincia, comunidad y proximidad.

### Modified Capabilities

_(ninguna)_

## Impact

- `assets/data/municipios.json` (~763 KB) y `estaciones.json` (~102 KB).
- `lib/core/catalogos`, `lib/features/explorar`, `lib/core/servicios/ubicacion.dart`.
- `geolocator` y permisos de ubicación solo cuando se pulsa «Cerca de mí».
- `scripts/generate_catalogs.py` y documentación de fuentes.

## Fuera de alcance

- Geocodificación inversa de direcciones o mapas de municipios.
- Búsqueda por código postal.
- Actualización automática de catálogos en segundo plano.
