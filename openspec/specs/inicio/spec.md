# inicio Specification

## Purpose
Resume en Inicio la previsión de los municipios favoritos y el último registro de las
estaciones favoritas con una presentación visual que permita entender el tiempo de un
vistazo, sin sustituir las pantallas de detalle.

## Requirements

### Requirement: Resumen visual de la previsión municipal

La app SHALL mostrar cada municipio favorito en Inicio con su nombre, provincia y la
previsión del día: escena visual del cielo, temperatura máxima y mínima, probabilidad
de precipitación y viento con dirección y velocidad cuando AEMET los publique.

#### Scenario: Previsión disponible

- **WHEN** el municipio tiene previsión cargada
- **THEN** la tarjeta muestra la escena del cielo, las temperaturas máxima y mínima, la
  probabilidad de precipitación y el viento con dirección y velocidad

#### Scenario: Datos de viento ausentes

- **WHEN** AEMET no publica dirección o velocidad del viento
- **THEN** la tarjeta muestra el resto del resumen y no inventa una flecha ni una
  velocidad

#### Scenario: Descripción del cielo larga

- **WHEN** la descripción del cielo no cabe en una línea
- **THEN** la tarjeta la muestra en varias líneas o la recorta con puntos suspensivos,
  sin desbordar el ancho disponible

### Requirement: Resumen visual del último registro de una estación

La app SHALL mostrar la observación más reciente de cada estación favorita con
temperatura, sensación térmica, humedad, viento, racha y hora del dato; si hay
precipitación o nieve medidas, SHALL indicarlas. La tarjeta NO SHALL mostrar un estado
del cielo que AEMET no haya publicado para la observación.

#### Scenario: Última observación disponible

- **WHEN** la estación tiene una observación cargada
- **THEN** la tarjeta muestra temperatura, sensación, humedad, viento con flecha y
  velocidad, racha y la hora del dato

#### Scenario: Precipitación o nieve medida

- **WHEN** la última observación registra precipitación o nieve mayor que cero
- **THEN** la tarjeta muestra el indicador correspondiente con su valor

#### Scenario: Estación sin estado del cielo

- **WHEN** la observación no incluye estado del cielo
- **THEN** la tarjeta usa el termómetro como referencia visual y no pinta sol, nubes ni
  lluvia inventados

### Requirement: Estados de Inicio

La app SHALL mostrar estados explícitos de carga, error, sin clave de AEMET y sin
favoritos en Inicio, en español, y SHALL mantener visibles las tarjetas que sí tengan
datos cuando otra falle.

#### Scenario: Cargando

- **WHEN** Inicio está consultando datos y aún no hay tarjetas
- **THEN** muestra un estado de carga claro

#### Scenario: Error de una tarjeta

- **WHEN** falla la consulta de un municipio o una estación
- **THEN** esa tarjeta muestra el error y las demás siguen funcionando

#### Scenario: Estaciones sin clave

- **WHEN** hay estaciones favoritas y no hay clave de AEMET ni servidor configurado
- **THEN** Inicio explica cómo configurar la clave y no realiza peticiones de
  observación

#### Scenario: Sin favoritos

- **WHEN** no hay municipios ni estaciones favoritos
- **THEN** Inicio muestra el estado vacío con la acción para explorar

### Requirement: Acciones desde las tarjetas

La app SHALL abrir la previsión o la estación al pulsar su tarjeta y SHALL permitir
quitar el favorito desde el botón de estrella, conservando los cambios en el
dispositivo.

#### Scenario: Abrir el detalle

- **WHEN** se pulsa una tarjeta de municipio o estación
- **THEN** se abre la pantalla de previsión o de estación correspondiente

#### Scenario: Quitar de favoritos

- **WHEN** se pulsa la estrella de una tarjeta
- **THEN** el favorito se elimina, la tarjeta desaparece y el cambio persiste tras
  reiniciar la app

### Requirement: Presentación adaptable

La app SHALL presentar las tarjetas en una columna en móviles estrechos y en hasta dos
columnas cuando el ancho lo permita, sin desbordamientos ni textos cortados en anchos
de 320 dp o superiores.

#### Scenario: Móvil estrecho

- **WHEN** el ancho disponible es de 320 dp
- **THEN** las tarjetas se apilan en una columna y su contenido sigue siendo legible

#### Scenario: Pantalla ancha

- **WHEN** el ancho disponible permite dos columnas
- **THEN** las tarjetas se distribuyen en dos columnas sin perder información

### Requirement: Sección Ahora del municipio principal

La app SHALL mostrar en Inicio una sección «Ahora» con la previsión de la hora actual del
municipio principal, situada después del resumen de avisos y antes de las tarjetas. SHALL
indicar el municipio, la hora del dato y que se trata de una previsión.

#### Scenario: Previsión de la hora actual disponible

- **GIVEN** un municipio principal con previsión horaria para la hora actual
- **WHEN** se abre Inicio
- **THEN** «Ahora» muestra el municipio, la hora, el cielo, la temperatura, la sensación,
  la precipitación, el viento, la racha y la humedad que AEMET publique

#### Scenario: Datos parciales

- **WHEN** AEMET no publica alguno de los valores de esa hora
- **THEN** la sección omite ese valor y muestra los demás, sin inventarlo

#### Scenario: Sin clave de AEMET

- **WHEN** no hay clave ni servidor configurado
- **THEN** la sección se muestra con los datos del XML público

#### Scenario: Sin municipios favoritos

- **WHEN** no hay municipios favoritos, aunque haya estaciones
- **THEN** la sección no aparece y no se consulta ninguna previsión horaria

#### Scenario: Móvil estrecho

- **WHEN** el ancho disponible es de 320 dp
- **THEN** el contenido de la sección es legible y no se desborda

### Requirement: Hora oficial del municipio en Ahora

La app SHALL elegir la hora de «Ahora» según la hora oficial del municipio, con
independencia de la zona horaria del dispositivo, y NO SHALL sustituirla por otra hora
si falta.

#### Scenario: Municipio de Canarias

- **GIVEN** un dispositivo con hora peninsular a las 14:20
- **WHEN** el municipio principal está en Canarias
- **THEN** la sección muestra la previsión de las 13:00

#### Scenario: Hora no publicada

- **WHEN** la previsión recibida no incluye la hora actual
- **THEN** la sección indica que no hay previsión para esta hora y no muestra otra

### Requirement: Estados de la sección Ahora

La app SHALL mostrar en «Ahora» estados propios de carga y error, en español, sin afectar
al resto de Inicio.

#### Scenario: Cargando

- **WHEN** se consulta la previsión horaria y aún no hay datos del municipio principal
- **THEN** la sección muestra un estado de carga con el nombre del municipio

#### Scenario: Error o sin conexión

- **WHEN** falla la consulta y no hay datos previos para la hora actual
- **THEN** la sección muestra el error y las tarjetas de Inicio siguen funcionando

#### Scenario: Fallo con datos previos

- **WHEN** falla una actualización y los datos ya cargados incluyen la hora actual
- **THEN** la sección mantiene esos datos

### Requirement: Actualización de la sección Ahora

La app SHALL actualizar «Ahora» al recargar Inicio, al volver a Inicio desde otra sección,
al reanudar la app con Inicio visible y al cambiar el municipio principal.

#### Scenario: Volver a Inicio en otra hora

- **GIVEN** «Ahora» mostraba las 14:00
- **WHEN** la persona vuelve a Inicio a las 15:05
- **THEN** la sección muestra la previsión de las 15:00

#### Scenario: Cambio de municipio durante una consulta

- **WHEN** cambia el municipio principal antes de terminar una consulta anterior
- **THEN** la sección nunca muestra los datos del municipio anterior como si fueran del
  nuevo

### Requirement: Abrir la previsión desde Ahora

La app SHALL abrir la previsión del municipio principal al pulsar la sección «Ahora».

#### Scenario: Pulsar la sección

- **WHEN** se pulsa «Ahora»
- **THEN** se abre Previsión con ese municipio seleccionado
