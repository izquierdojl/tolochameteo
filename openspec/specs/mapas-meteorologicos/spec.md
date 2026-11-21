# mapas-meteorologicos Specification

## Purpose
Permite ver la lluvia sobre el mapa de España con radares animados y acceder a los mapas
oficiales de AEMET, manteniendo la app útil cuando no hay conexión o el radar falla.

## Requirements

### Requirement: Mapa base con atribución

La app SHALL mostrar un mapa base de OpenStreetMap con la atribución «© OpenStreetMap
contributors» visible y un aviso de que las teselas necesitan conexión.

#### Scenario: Abrir Mapas

- **WHEN** el usuario entra en Mapas
- **THEN** ve el mapa de España con la atribución y los controles de radar

### Requirement: Radar animado de RainViewer

La app SHALL cargar los fotogramas de radar de RainViewer de las últimas dos horas y
SHALL permitir reproducirlos, pausarlos, avanzar/retroceder y elegir un fotograma con un
slider, mostrando la hora del fotograma.

#### Scenario: Reproducir la animación

- **WHEN** el usuario pulsa reproducir
- **THEN** los fotogramas avanzan automáticamente y el slider y la hora se actualizan

#### Scenario: RainViewer no responde

- **WHEN** falla el manifiesto o las teselas de RainViewer
- **THEN** el mapa base sigue visible y la app muestra un aviso, sin bloquear el resto

### Requirement: Radar de AEMET

La app SHALL ofrecer la composición nacional de radares de AEMET como capa
georreferenciada sobre el mapa, con sus fotogramas recientes, sin requerir clave.

#### Scenario: Cambiar a AEMET

- **WHEN** el usuario elige la fuente AEMET
- **THEN** la app carga la timeline, superpone la imagen con sus bounds y muestra la
  atribución de AEMET

#### Scenario: Cambiar de fotograma

- **WHEN** el usuario mueve el slider o pulsa siguiente
- **THEN** se muestra la imagen del fotograma correspondiente y su hora

### Requirement: Fuente y visibilidad del radar

La app SHALL permitir elegir RainViewer, AEMET o «Sin radar», y ocultar/mostrar la capa
activa sin perder el mapa base.

#### Scenario: Ocultar radar

- **WHEN** el usuario pulsa el icono de visibilidad
- **THEN** la capa de radar desaparece y el mapa base sigue interactivo

### Requirement: Mapas oficiales de AEMET

La app SHALL ofrecer accesos a los mapas oficiales de AEMET: radar, satélite, rayos,
mapas del tiempo y avisos meteorológicos.

#### Scenario: Abrir mapas oficiales

- **WHEN** el usuario pulsa «Mapas AEMET»
- **THEN** se abre una hoja con esas opciones y cada una abre el navegador externo

### Requirement: Mapas opcionales

La app SHALL explicar que los mapas requieren conexión y SHALL mantener la previsión,
los favoritos y las estaciones operativos si el radar o las teselas fallan.

#### Scenario: Sin conexión

- **WHEN** el usuario abre Mapas sin conexión
- **THEN** la app muestra un estado de error del radar y no bloquea la navegación
