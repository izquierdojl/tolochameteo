# prevision-municipal Specification

## Purpose
Ofrece la previsión municipal de AEMET para los próximos siete días y las próximas 48
horas, con todos los datos relevantes y una alternativa sin clave para que la app sea
útil desde el primer arranque.

## Requirements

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

### Requirement: Previsión horaria de 48 horas

La app SHALL mostrar la previsión hora a hora hasta 48 horas, con estado del cielo,
temperatura, sensación, humedad, precipitación, probabilidad, nieve, viento y racha, e
identificar el día al que pertenece cada hora mediante una banda resaltada a todo el
ancho, sin dedicar una columna exclusiva al día.

#### Scenario: Gráfico y tabla

- **WHEN** el usuario cambia a la pestaña «48 horas» con un ancho disponible de 600 dp o
  más
- **THEN** ve un gráfico de temperatura y precipitación y una tabla con todas las horas y
  columnas, sin columna «Día»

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

### Requirement: Vista horaria compacta en ancho estrecho

Con menos de 600 dp de ancho disponible, la app SHALL mostrar la previsión horaria sin
desplazamiento horizontal, agrupada por día y por franjas (madrugada 00-06, mañana 06-12,
tarde 12-18 y noche 18-24), con una fila-resumen por franja que se despliega al tocarla.

#### Scenario: Móvil estrecho

- **WHEN** el ancho disponible para la tarjeta es de 320 dp
- **THEN** la previsión horaria no se desplaza en horizontal y ninguna etiqueta ni valor
  desborda su celda

#### Scenario: Resumen de franja

- **WHEN** una franja está plegada
- **THEN** su fila muestra el rango horario, el estado del cielo, la temperatura mínima y
  máxima, la precipitación acumulada y la racha máxima de las horas que contiene

#### Scenario: Franja inicial desplegada

- **WHEN** se abre la vista compacta
- **THEN** la franja que contiene la primera hora de la serie aparece desplegada y las
  demás plegadas

#### Scenario: Franja incompleta

- **WHEN** la serie empieza a mitad de una franja o termina en otra
- **THEN** la franja muestra solo las horas disponibles y su resumen se calcula con ellas

#### Scenario: Franja sin datos

- **WHEN** ninguna hora de una franja trae un valor para un campo del resumen
- **THEN** ese campo muestra un guion y no se inventa un valor

### Requirement: Hora compacta con detalle desplegable

En la vista compacta, cada hora SHALL mostrar hora, estado del cielo, temperatura,
precipitación con su probabilidad y viento con su racha. Al tocarla SHALL desplegar el
detalle con sensación térmica, humedad, nieve y probabilidad de nieve.

#### Scenario: Hora plegada

- **WHEN** una franja está desplegada
- **THEN** cada hora muestra hora, cielo, temperatura, precipitación con probabilidad y
  viento con racha en una fila de alto limitado

#### Scenario: Detalle de una hora

- **WHEN** el usuario toca una hora
- **THEN** se despliega el detalle con sensación, humedad, nieve y probabilidad de nieve,
  y al volver a tocarla se pliega

#### Scenario: Sin nieve

- **WHEN** una hora no tiene nieve ni probabilidad de nieve
- **THEN** el detalle no muestra esos campos

#### Scenario: Descripción del cielo

- **WHEN** el usuario toca una hora con descripción del estado del cielo
- **THEN** el detalle incluye esa descripción, que en la tabla completa solo aparece como
  ayuda del icono

### Requirement: Cabecera horaria compacta

La cabecera del bloque de previsión horaria SHALL ocupar el menor alto posible: el título
y los días del periodo SHALL ir en la misma línea cuando quepan, y la nota sobre la hora
local y la acumulación de precipitación SHALL seguir accesible sin ocupar una línea
permanente en la vista compacta.

#### Scenario: Nota accesible

- **WHEN** el usuario consulta la previsión horaria en un móvil
- **THEN** puede leer que la hora es local y que la precipitación y la nieve se acumulan
  en la hora siguiente mediante un control de información, sin que la nota fije alto en
  la cabecera
