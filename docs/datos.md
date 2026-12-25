# Datos y fuentes

## Previsión municipal

- **AEMET OpenData** cuando hay clave configurada.
- **XML público de AEMET** cuando no hay clave o cuando OpenData falla.
- La UI indica la fuente usada (`AEMET OpenData` o `AEMET XML público`).
- La previsión diaria incluye siete días y las muestras de temperatura de
  06/12/18/24 h. La horaria cubre 48 h.

## Estaciones

- **Observación actual y últimas horas**: AEMET OpenData; requiere clave.
- **Climatología validada**: AEMET OpenData; AEMET la publica con unos cuatro
  días de retraso y la app avisa de ello.
- **Resumen diario provisional**: endpoint público de la web de AEMET
  (`/es/api-eltiempo/udat/tablas-graficas/diario/...`), sin clave. Se muestra
  separado, antes de la climatología validada y etiquetado como provisional.
- La observación no incluye estado del cielo; la app no lo inventa y usa el
  termómetro como referencia visual.

## Avisos oficiales

- **Fuente**: feed público Atom de AEMET y XML CAP 1.2, sin clave.
- **Filtrado local**: se descarga el estado completo en `tar.gz`, se extraen los CAP
  activos y se cruzan sus polígonos con los favoritos. «Afecta» significa que la
  coordenada está dentro de la zona; «cerca» que está fuera pero dentro del radio
  configurado (15 km por defecto).
- **Niveles**: amarillo, naranja y rojo. Los avisos verdes no se muestran.
- **Web**: se sirve por la ruta pública `/aemet-avisos` del proxy para evitar CORS.
- La app no sustituye a los canales oficiales de emergencia.

## Catálogos locales

- **Municipios**: INE/IGN a partir del dataset `spanish-cities-info`, con
  coordenadas. Permite buscar por nombre, provincia, comunidad y cercanía.
- **Estaciones**: inventario de AEMET OpenData en una instantánea versionada.
- Los catálogos viven en `assets/data/` y no dependen de que la API esté
  disponible.

## Mapas

- **OpenStreetMap**: mapa base, © OpenStreetMap contributors (ODbL).
- **RainViewer**: radar global de lluvia, uso personal/educativo con atribución.
- **AEMET**: composición de radares y enlaces a los mapas oficiales (radar,
  satélite, rayos y avisos).
- Los mapas requieren conexión; la previsión y las estaciones siguen funcionando
  sin ellos. La atribución está visible en el mapa y en Acerca de.

## Caché

| Dato | Duración |
|---|---|
| Previsión diaria y horaria | 10 min |
| Observación de estación | 5 min |
| Climatología validada | 30 min |
| Resumen diario provisional | 10 min |
| Avisos CAP | 5 min |

La recarga manual limpia la caché y vuelve a consultar.

## Unidades

Las cantidades se guardan en unidades del SI cuando aplica y se formatean en la
UI: °C, km/h, mm, m, hPa y horas. Las fechas y números se muestran en español.

## Privacidad

- Sin cuentas, telemetría ni backend de datos.
- La clave de AEMET, los favoritos y el tema se guardan solo en el dispositivo.
- La ubicación se solicita únicamente al pulsar «Cerca de mí» y no se almacena.
- La app consulta la última versión en la API pública de GitHub, como mucho una vez cada
  24 horas y sin enviar datos personales; se puede desactivar en Ajustes.
- El servidor central es opcional y solo añade la clave de AEMET en un proxy de
  lectura; no guarda datos de usuario.

## Atribuciones

- **AEMET**: © AEMET. Autorizado el uso de la información y su reproducción
  citando a AEMET como autora de la misma. Avisos oficiales del Plan Meteoalerta.
  <https://www.aemet.es/es/nota_legal>
- **OpenStreetMap**: © OpenStreetMap contributors (ODbL).
  <https://www.openstreetmap.org/copyright>
- **RainViewer**: <https://www.rainviewer.com/>

La licencia MIT del repositorio cubre el código; no sustituye las condiciones de
los datos y servicios de terceros.
