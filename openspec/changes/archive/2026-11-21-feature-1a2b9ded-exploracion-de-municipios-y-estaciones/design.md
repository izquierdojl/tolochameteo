# Design

## Catálogos

- `Catalogo` carga una sola vez `assets/data/municipios.json` y `estaciones.json` con
  `rootBundle`; mantiene listas e índices por id.
- El JSON usa claves cortas (`id`, `n`, `p`, `c`, `lat`, `lon`, `alt`) para reducir
  tamaño. `Municipio.desdeJson` y `Estacion.desdeJson` lo convierten a modelos.
- `scripts/generate_catalogs.py` descarga las fuentes, normaliza coordenadas DMS de las
  estaciones y escribe JSON determinista.

## Búsqueda

- `normalizarTexto` elimina acentos, mayúsculas y signos; permite buscar «avila» y
  encontrar «Ávila».
- Filtros: comunidad autónoma → provincia; si la comunidad cambia, se limpia la
  provincia incompatible.
- Si hay posición, se ordena por `Catalogo.distanciaKm` (Haversine) y se muestra la
  distancia; si no, por nombre.
- Límite de 200 resultados para mantener la UI ágil; los filtros permiten acotar más.

## Ubicación

- `ServicioUbicacion` usa `geolocator` con precisión media y timeout de 20 s.
- Solo se invoca al pulsar «Cerca de mí»; no se guarda la posición.
- Si el servicio está desactivado, el permiso se deniega o la plataforma no lo soporta,
  se muestra un mensaje y la búsqueda sigue funcionando sin orden por cercanía.

## Verificación

- Tests de normalización y distancia.
- Builds para comprobar que `geolocator` compila en Android/Linux/web.
