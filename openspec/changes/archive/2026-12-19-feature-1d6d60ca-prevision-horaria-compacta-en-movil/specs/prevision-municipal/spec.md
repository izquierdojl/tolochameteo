## MODIFIED Requirements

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

## ADDED Requirements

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
