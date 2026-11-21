# Design

## Modelo y persistencia

- `Favorito` con `tipo` (`municipio`/`estacion`), id, nombre, provincia, comunidad,
  coordenadas y altitud opcional. Clave estable `tipo:id`.
- `FavoritosRepositorio` guarda una lista JSON en `shared_preferences`; `cargar()` tolera
  JSON inválido y devuelve lista vacía.
- `FavoritosController` expone listas separadas por tipo, `esFavorito`, `alternar*` y
  notifica a la UI; Inicio escucha los cambios para refrescar resúmenes.

## Configuración

- `ConfiguracionRepositorio` guarda `aemet_api_key` y `tema`.
- `ConfiguracionController` carga al arrancar, actualiza el `AemetCliente` y permite
  probar la clave contra `/maestro/municipio/28079`.
- La clave se muestra oculta por defecto; se guarda solo en el dispositivo.
- `AcercaDePantalla` usa `package_info_plus`, `showLicensePage` y enlaces externos.

## UI

- Ajustes: tarjetas de AEMET, apariencia, fuentes, Acerca de y nota de privacidad.
- Inicio: onboarding si no hay favoritos; tarjetas de municipios con resumen diario y de
  estaciones con última observación; aviso si faltan clave o datos.
- Errores de red/clave se muestran en español con acción de reintento o ajustes.

## Verificación

- Tests de `normalizarTexto`, persistencia tolerante (pendiente de ampliar) y análisis
  estático; la UI se comprueba con builds y ejecución manual.
