# Spec Delta

## MODIFIED Requirements

### Requirement: Previsión diaria de siete días

La app SHALL mostrar hasta siete días de previsión municipal, con hoy como primera
tarjeta y el resto en orden cronológico. Cada día SHALL reunir todos los datos
disponibles de AEMET en un resumen compacto y un detalle expandible.

#### Scenario: Municipio con previsión completa

- **WHEN** el usuario abre la previsión de un municipio con datos
- **THEN** ve las tarjetas de los días con hoy primero y puede expandir el detalle de
  cualquiera de ellas sin desbordamientos

#### Scenario: Día sin algunos campos

- **WHEN** AEMET omite la cota de nieve o el UV de un día
- **THEN** el resumen omite esos indicadores y el detalle muestra solo los datos
  disponibles, sin inventar valores

#### Scenario: Descripción del cielo larga

- **WHEN** un periodo tiene una descripción como «Muy nuboso con lluvia escasa» y no cabe
  en una línea
- **THEN** el detalle la muestra en varias líneas o la recorta con puntos suspensivos,
  sin desbordar el ancho disponible

#### Scenario: Periodo con datos incompletos

- **WHEN** un periodo no tiene viento, probabilidad o cota de nieve
- **THEN** el detalle muestra los datos disponibles y omite los ausentes, sin ocultar el
  periodo

#### Scenario: Menos de siete días

- **WHEN** AEMET devuelve menos de siete días para el municipio
- **THEN** la app muestra los días disponibles con hoy primero y no pinta tarjetas vacías

### Requirement: Muestras de temperatura cada seis horas

La app SHALL mostrar, cuando AEMET las publique, las muestras de temperatura y sensación
de las 06, 12, 18 y 24 horas de cada día en el detalle expandible de la previsión diaria.

#### Scenario: Muestras disponibles

- **WHEN** AEMET publica muestras de temperatura para un día
- **THEN** al expandir el detalle del día, la tarjeta muestra una secuencia compacta con
  la hora y la temperatura de cada muestra

#### Scenario: Muestra ausente

- **WHEN** falta una de las muestras de temperatura
- **THEN** el detalle omite esa muestra y sigue mostrando las demás sin error

#### Scenario: Sin muestras

- **WHEN** AEMET no publica ninguna muestra de temperatura para un día
- **THEN** el detalle no pinta la franja de temperatura y el resumen mantiene la máxima y
  la mínima

## ADDED Requirements

### Requirement: Resumen diario compacto

La app SHALL mostrar cada día plegado en una sola línea con la fecha, el estado del
cielo, la temperatura máxima y mínima, la probabilidad de precipitación, una flecha con la
dirección del viento y su velocidad, y una barra debajo que sitúe la máxima y la mínima
dentro del rango térmico de la semana. Hoy SHALL ir primera y resaltada, y el resto de
datos SHALL quedar en el detalle.

#### Scenario: Semana cargada

- **WHEN** el usuario consulta una semana con varios días
- **THEN** ve una tarjeta compacta por día, en una sola línea, con hoy primera y
  resaltada, el viento del día y una barra que usa el rango térmico de toda la semana

#### Scenario: Ancho estrecho

- **WHEN** la tarjeta se muestra en una pantalla de 320 px de ancho
- **THEN** la línea se reduce para caber sin desbordar y mantiene visibles el día, la
  fecha, el cielo, las temperaturas, la probabilidad y el viento

#### Scenario: Bloque derecho alineado

- **WHEN** el usuario mira varias tarjetas
- **THEN** la probabilidad, el viento, las temperaturas y el icono del cielo forman un
  bloque alineado a la derecha, en ese orden

#### Scenario: Día sin probabilidad de precipitación

- **WHEN** AEMET no publica probabilidad para un día
- **THEN** el resumen omite el indicador de precipitación y no muestra un guion

#### Scenario: Día sin viento

- **WHEN** AEMET no publica dirección ni velocidad del viento para un día
- **THEN** el resumen omite el indicador de viento y no muestra un guion

#### Scenario: Día sin temperatura máxima o mínima

- **WHEN** falta la máxima o la mínima de un día
- **THEN** el resumen muestra el dato disponible y omite la barra de rango

#### Scenario: Descripción fuera del resumen

- **WHEN** el usuario mira la lista de días sin expandir ninguna tarjeta
- **THEN** el resumen no muestra la descripción textual del cielo, que queda en el
  detalle del día

#### Scenario: La racha no se muestra en el resumen

- **WHEN** el usuario mira una tarjeta plegada
- **THEN** el resumen muestra la flecha de dirección y la velocidad del viento, pero no la
  racha, que queda en el detalle

### Requirement: Detalle diario expandible

El detalle de cada día SHALL estar plegado por defecto y SHALL expandirse con una acción
del usuario. SHALL incluir la descripción del cielo, los periodos (con su cielo,
probabilidad, viento, racha y cota), las muestras de 6 h, la racha del día, la sensación
térmica, la humedad, el UV y la cota de nieve cuando AEMET los publique, sin expansores
anidados ni repetir la humedad, el UV, la sensación o la cota en el resumen.

#### Scenario: Plegado por defecto

- **WHEN** el usuario abre la previsión de un municipio
- **THEN** ningún detalle está expandido y al tocar una tarjeta se despliega su detalle

#### Scenario: Periodos del día

- **WHEN** el usuario expande un día con periodos publicados
- **THEN** ve los periodos organizados con el cielo, la probabilidad, el viento y la
  racha de cada uno

#### Scenario: Día sin periodos

- **WHEN** un día no tiene datos por periodos
- **THEN** el detalle no muestra la sección de periodos y sigue mostrando el resto

#### Scenario: Día sin datos adicionales

- **WHEN** un día no tiene humedad, UV ni cota de nieve
- **THEN** el detalle no muestra secciones vacías y no desborda la tarjeta

#### Scenario: Datos sin duplicar

- **WHEN** el usuario expande un día
- **THEN** la humedad, el UV, la sensación y la cota aparecen una sola vez en el detalle
  y no se repiten en el resumen

### Requirement: Pie de fuente y actualización

La app SHALL mostrar al pie de la previsión la fuente usada y la actualización de la
pestaña activa. NO SHALL mostrar una tarjeta de identidad del municipio; el municipio se
identifica en el selector de favoritos.

#### Scenario: Pie visible

- **WHEN** la previsión de la pestaña activa tiene datos
- **THEN** el pie muestra la fuente y la actualización

#### Scenario: Sin datos

- **WHEN** la pestaña activa no tiene datos
- **THEN** el pie no muestra fuente ni actualización

#### Scenario: Cambio de pestaña

- **WHEN** el usuario cambia entre «7 días» y «48 horas»
- **THEN** el pie muestra la fuente y la actualización de la pestaña activa

#### Scenario: Sin tarjeta de identidad

- **WHEN** el usuario abre la previsión de un municipio
- **THEN** la parte superior no repite el nombre ni el tiempo del municipio; el selector
  de favoritos es la identidad

#### Scenario: Carga y error

- **WHEN** la previsión está cargando o falla la consulta
- **THEN** el listado muestra el estado de carga o el error con reintento y el pie no
  muestra datos
