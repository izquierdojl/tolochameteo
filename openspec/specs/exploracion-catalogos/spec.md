# exploracion-catalogos Specification

## Purpose
Permite encontrar municipios y estaciones de forma rápida por nombre, ubicación
administrativa o cercanía, usando catálogos locales que no dependen de la API de AEMET.

## Requirements

### Requirement: Catálogo local de municipios

La app SHALL incluir un catálogo local de los municipios de España con código INE,
nombre, provincia, comunidad autónoma y coordenadas, cargado desde los assets.

#### Scenario: Arranque sin red

- **WHEN** la app arranca sin conexión
- **THEN** la búsqueda de municipios funciona con el catálogo local

### Requirement: Catálogo local de estaciones

La app SHALL incluir un catálogo local de estaciones de AEMET con indicativo, nombre,
provincia, comunidad, altitud y coordenadas.

#### Scenario: Buscar una estación por indicativo

- **WHEN** el usuario escribe «3195» en Explorar → Estaciones
- **THEN** aparece «MADRID, RETIRO» con su provincia y altitud

### Requirement: Búsqueda por texto, provincia y comunidad

La app SHALL permitir buscar por nombre (sin distinguir mayúsculas ni acentos), filtrar
por comunidad autónoma y provincia, y combinar ambos filtros. Al cambiar de comunidad,
la provincia incompatible SHALL limpiarse.

#### Scenario: Buscar «avila»

- **WHEN** el usuario escribe «avila» en Municipios
- **THEN** aparecen los municipios de Ávila y los que contienen «Ávila» en el nombre,
  aunque el texto no lleve tilde

#### Scenario: Filtrar por comunidad

- **WHEN** el usuario elige «Galicia» como comunidad
- **THEN** la lista de provincias se limita a A Coruña, Lugo, Ourense y Pontevedra y los
  resultados solo muestran municipios gallegos

### Requirement: Búsqueda por cercanía

La app SHALL ofrecer «Cerca de mí» para solicitar la ubicación del dispositivo y ordenar
municipios y estaciones por distancia. Si no hay permiso, el servicio está desactivado o
la plataforma no lo soporta, SHALL explicarlo y mantener la búsqueda normal.

#### Scenario: Ubicación concedida

- **WHEN** el usuario pulsa «Cerca de mí» y concede el permiso
- **THEN** los resultados se ordenan de menor a mayor distancia y muestran la distancia

#### Scenario: Permiso denegado

- **WHEN** el usuario deniega el permiso de ubicación
- **THEN** la app muestra un mensaje accionable y los resultados siguen ordenados por
  nombre

### Requirement: Favoritos desde los resultados

La app SHALL permitir marcar o desmarcar un municipio o estación como favorito desde la
lista de resultados y SHALL abrir su detalle al pulsar la fila.

#### Scenario: Guardar desde Explorar

- **WHEN** el usuario pulsa la estrella de un resultado
- **THEN** el favorito queda guardado y la lista refleja el estado relleno
