## ADDED Requirements

### Requirement: Tablas de estación compactas en ancho estrecho

Con menos de 600 dp de ancho disponible, las tablas «Últimas horas», «Días recientes» y
«Climatología validada» SHALL mostrarse sin desplazamiento horizontal, con las columnas
clave visibles y el resto de valores en un detalle desplegable por fila. Con 600 dp o más
SHALL mostrarse la tabla completa.

#### Scenario: Móvil estrecho

- **WHEN** el ancho disponible para la tarjeta es de 320 dp
- **THEN** ninguna de las tres tablas se desplaza en horizontal y ninguna etiqueta ni
  valor desborda su celda

#### Scenario: Pantalla ancha

- **WHEN** el ancho disponible es de 600 dp o más
- **THEN** cada tabla muestra todas sus columnas

#### Scenario: Cambio de ancho

- **WHEN** la ventana se redimensiona a través del umbral de 600 dp
- **THEN** la tabla cambia de vista sin perder los datos mostrados

### Requirement: Observación horaria compacta

En la vista compacta, la tabla «Últimas horas» SHALL mostrar por fila la hora,
temperatura, precipitación y viento con su racha, y SHALL desplegar al tocar la fila la
sensación térmica y la humedad. Las filas SHALL seguir ordenadas de más reciente a más
antigua.

#### Scenario: Fila plegada

- **WHEN** la tabla compacta muestra una observación
- **THEN** la fila incluye hora, temperatura, precipitación y viento con racha

#### Scenario: Detalle de una fila

- **WHEN** el usuario toca una fila
- **THEN** se despliega la sensación y la humedad de esa hora, y al volver a tocarla se
  pliega

#### Scenario: Campos no disponibles

- **WHEN** una observación no trae sensación o humedad
- **THEN** el detalle muestra un guion en ese campo y no inventa valores

### Requirement: Tablas diarias compactas

En la vista compacta, «Días recientes» y «Climatología validada» SHALL mostrar por fila el
día, la temperatura mínima y máxima y la precipitación, y SHALL desplegar al tocar la fila
la temperatura media, el viento y la racha. El orden de más reciente a más antiguo, la
etiqueta «Provisional» y los avisos de validación SHALL mantenerse.

#### Scenario: Fila diaria plegada

- **WHEN** la tabla compacta muestra un día
- **THEN** la fila incluye día, mínima, máxima y precipitación

#### Scenario: Detalle de un día

- **WHEN** el usuario toca un día
- **THEN** se despliegan la media, el viento y la racha de ese día con sus unidades

#### Scenario: Avisos mantenidos

- **WHEN** la tabla es la de días recientes o la climatología validada con retraso
- **THEN** la etiqueta «Provisional» y el aviso correspondiente siguen visibles en la
  vista compacta

#### Scenario: Orden mantenido

- **WHEN** hay varios días
- **THEN** el más reciente aparece en la primera fila y el periodo cubierto sigue
  calculándose sobre el conjunto completo
