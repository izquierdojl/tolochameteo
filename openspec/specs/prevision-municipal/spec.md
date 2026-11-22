# prevision-municipal Specification

## Purpose
Ofrece la previsión municipal de AEMET para los próximos siete días y las próximas 48
horas, con todos los datos relevantes y una alternativa sin clave para que la app sea
útil desde el primer arranque.

## Requirements

### Requirement: Previsión diaria de siete días

La app SHALL mostrar hasta siete días de previsión municipal con fecha, estado del cielo,
temperatura máxima y mínima, sensación térmica, probabilidad de precipitación, viento y
racha, humedad, cota de nieve, UV y el detalle por periodos cuando AEMET lo publique. El
detalle por periodos SHALL presentarse organizado visualmente por periodo, con el cielo,
la probabilidad de precipitación, el viento y la racha, y NO SHALL desbordar la tarjeta
cuando la descripción sea larga.

#### Scenario: Municipio con previsión completa

- **WHEN** el usuario abre la previsión de un municipio con datos
- **THEN** ve las tarjetas de los días con todos los campos disponibles y el detalle por
  periodos visible o expandible, sin desbordamientos

#### Scenario: Día sin algunos campos

- **WHEN** AEMET omite la cota de nieve o el UV de un día
- **THEN** la tarjeta muestra «—» en esos campos y sigue mostrando el resto

#### Scenario: Descripción del cielo larga

- **WHEN** un periodo tiene una descripción como «Muy nuboso con lluvia escasa» y no cabe
  en una línea
- **THEN** la tarjeta la muestra en varias líneas o la recorta con puntos suspensivos,
  sin desbordar el ancho disponible

#### Scenario: Periodo con datos incompletos

- **WHEN** un periodo no tiene viento, probabilidad o cota de nieve
- **THEN** la tarjeta muestra los datos disponibles y «—» en los que falten, sin ocultar
  el periodo

### Requirement: Previsión horaria de 48 horas

La app SHALL mostrar la previsión hora a hora hasta 48 horas, con estado del cielo,
temperatura, sensación, humedad, precipitación, probabilidad, nieve, viento y racha, e
identificar el día al que pertenece cada hora mediante una banda resaltada a todo el
ancho, sin dedicar una columna exclusiva al día.

#### Scenario: Gráfico y tabla

- **WHEN** el usuario cambia a la pestaña «48 horas»
- **THEN** ve un gráfico de temperatura y precipitación y una tabla con todas las horas y
  columnas, desplazable horizontalmente y sin columna «Día»

#### Scenario: Días en la cabecera

- **WHEN** la serie horaria abarca dos días
- **THEN** la cabecera del bloque identifica el primer y el último día con su nombre y
  fecha, usando «Hoy» y «Mañana» cuando correspondan

#### Scenario: Cambio de día en la tabla

- **WHEN** la serie pasa de un día a otro a las 00:00
- **THEN** una banda resaltada a todo el ancho muestra el día nuevo y las filas
  siguientes pertenecen a ese día sin repetir la fecha

#### Scenario: Medianoche en el gráfico

- **WHEN** el gráfico cubre un cambio de día
- **THEN** el eje temporal marca la medianoche con la fecha del nuevo día

### Requirement: Fuente AEMET y fallback sin clave

La app SHALL usar AEMET OpenData cuando haya clave configurada y SHALL usar el XML
público de AEMET cuando no haya clave o cuando OpenData falle. La UI SHALL indicar la
fuente usada.

#### Scenario: Sin clave

- **WHEN** el usuario consulta la previsión sin clave de AEMET
- **THEN** la app obtiene el XML público y muestra «AEMET XML público»

#### Scenario: OpenData no disponible

- **WHEN** OpenData devuelve un error de red o límite de peticiones
- **THEN** la app intenta el XML público y, si también falla, muestra un error con
  reintento

### Requirement: Caché y actualización

La app SHALL cachear la previsión durante al menos 10 minutos y SHALL permitir
recargarla manualmente.

#### Scenario: Volver a la previsión

- **WHEN** el usuario vuelve a un municipio ya consultado hace menos de 10 minutos
- **THEN** la previsión aparece sin una nueva petición a AEMET

#### Scenario: Recargar

- **WHEN** el usuario pulsa el botón de recarga
- **THEN** la app limpia la caché y vuelve a consultar la fuente

### Requirement: Estados de previsión

La app SHALL mostrar estados explícitos de carga, error, sin municipio y sin datos, en
español, con una acción para resolverlos cuando sea posible.

#### Scenario: Error de red

- **WHEN** no hay conexión y fallan OpenData y XML
- **THEN** la app muestra un mensaje de error y un botón «Reintentar»

### Requirement: Muestras de temperatura cada seis horas

La app SHALL mostrar, cuando AEMET las publique, las muestras de temperatura y sensación
de las 06, 12, 18 y 24 horas de cada día en la previsión diaria, junto a la máxima y la
mínima.

#### Scenario: Muestras disponibles

- **WHEN** AEMET publica muestras de temperatura para un día
- **THEN** la tarjeta muestra una secuencia compacta con la hora y la temperatura de cada
  muestra

#### Scenario: Muestra ausente

- **WHEN** falta una de las muestras de temperatura
- **THEN** la tarjeta omite esa muestra y sigue mostrando las demás sin error

#### Scenario: Sin muestras

- **WHEN** AEMET no publica ninguna muestra de temperatura para un día
- **THEN** la tarjeta muestra la máxima y la mínima y no pinta una franja vacía
