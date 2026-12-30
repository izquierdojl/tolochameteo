# Spec Delta

## ADDED Requirements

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
