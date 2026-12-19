# observacion-estaciones Specification

## Purpose
Muestra lo que han medido realmente las estaciones de AEMET: condiciones actuales,
evolución de las últimas horas y resumen climatológico de los últimos días.

## Requirements

### Requirement: Observación actual de una estación

La app SHALL mostrar la observación más reciente de una estación con temperatura,
sensación, humedad, presión, viento, racha, precipitación, nieve, visibilidad e
insolación cuando AEMET los publique, junto con la hora del dato.

#### Scenario: Estación con datos completos

- **WHEN** el usuario abre una estación con observación reciente
- **THEN** la tarjeta «Ahora» muestra los valores y la hora del último dato

#### Scenario: Campos ausentes

- **WHEN** AEMET no publica visibilidad o insolación para una estación
- **THEN** la app muestra «—» en esos campos y el resto sigue visible

### Requirement: Últimas horas

La app SHALL mostrar la evolución de las últimas horas de la estación con una tabla y un
gráfico de temperatura y precipitación. La tabla SHALL ordenarse de más reciente a más
antiguo; el gráfico SHALL mantener el orden cronológico.

#### Scenario: Serie horaria

- **WHEN** AEMET devuelve varias horas
- **THEN** la app muestra la tabla de más reciente a más antiguo, el gráfico en orden
  cronológico y la hora local de cada observación

#### Scenario: Una sola hora

- **WHEN** AEMET devuelve una única observación
- **THEN** la tabla muestra esa fila y el gráfico no se pinta si no hay serie suficiente

#### Scenario: Sin observaciones

- **WHEN** AEMET no devuelve observaciones recientes
- **THEN** la app muestra el estado vacío de la estación y no pinta una tabla vacía

### Requirement: Climatología diaria de los últimos días

La app SHALL mostrar hasta siete días de valores climatológicos diarios validados:
temperatura media, mínima y máxima, precipitación, viento medio y racha, junto con el
periodo que cubren.

#### Scenario: Datos con retraso

- **WHEN** la climatología llega con varios días de retraso
- **THEN** la app muestra los últimos días disponibles, indica el periodo cubierto y
  avisa de que AEMET publica estos datos validados con unos cuatro días de retraso

#### Scenario: Retraso superior al habitual

- **WHEN** el último día disponible es anterior a ayer
- **THEN** la app indica que los días más recientes todavía no están validados y que no
  se trata de un error de la app

#### Scenario: Climatología al día

- **WHEN** el último día disponible es ayer o hoy
- **THEN** la app muestra el periodo cubierto sin el aviso de retraso

### Requirement: Clave de AEMET necesaria

La app SHALL requerir la clave de AEMET OpenData para consultar estaciones y SHALL
explicar en español cómo obtenerla y dónde configurarla. Sin clave no SHALL hacer
peticiones de observación.

#### Scenario: Sin clave

- **WHEN** el usuario abre Estaciones sin clave
- **THEN** la app muestra una tarjeta explicativa con el botón «Abrir Ajustes» y no llama
  a AEMET

#### Scenario: Clave rechazada

- **WHEN** AEMET devuelve 401 para la observación
- **THEN** la app muestra un error accionable y mantiene la previsión disponible

### Requirement: Favoritos de estaciones

La app SHALL permitir guardar una estación como favorita y abrirla directamente desde
Inicio o desde el selector de Estaciones.

#### Scenario: Abrir desde Inicio

- **WHEN** el usuario pulsa una estación favorita en Inicio
- **THEN** se abre la pantalla de Estaciones con esa estación seleccionada

### Requirement: Resumen diario provisional de los días recientes

La app SHALL mostrar, cuando AEMET lo publique, un bloque separado con el resumen diario
provisional de los días posteriores al último día validado, con temperatura media,
mínima y máxima, precipitación, viento máximo y racha. El bloque SHALL ir antes de la
climatología validada y SHALL etiquetarse como provisional.

#### Scenario: Días provisionales disponibles

- **WHEN** AEMET devuelve días provisionales posteriores al último día validado
- **THEN** la app muestra «Días recientes» antes de la climatología validada, con la
  etiqueta «Provisional», el periodo, la hora de actualización y los valores de esos
  días, sin repetir los días ya validados

#### Scenario: Sin días nuevos

- **WHEN** el resumen provisional no aporta días posteriores al último día validado
- **THEN** el bloque no se muestra y la tabla de climatología validada sigue visible con
  su aviso de retraso

#### Scenario: Fallo del resumen provisional

- **WHEN** la consulta del resumen provisional falla o el XML no es válido
- **THEN** la app mantiene la observación y la climatología validadas y no muestra un
  error bloqueante

#### Scenario: Sin climatología validada

- **WHEN** no hay climatología validada pero sí resumen provisional
- **THEN** la app muestra el bloque provisional con los días disponibles

#### Scenario: Campos no disponibles

- **WHEN** el resumen provisional no trae humedad, presión o viento medio
- **THEN** el bloque muestra solo las columnas disponibles y no inventa valores

#### Scenario: Carácter provisional

- **WHEN** se muestran datos del resumen reciente
- **THEN** la app indica que son provisionales, que AEMET los somete solo a control de
  calidad en tiempo real y que pueden variar respecto a los datos validados

### Requirement: Orden reciente primero en las tablas diarias

Las tablas «Días recientes» y «Climatología validada» SHALL ordenarse de más reciente a
más antiguo. El periodo cubierto SHALL calcularse sobre el conjunto completo de días, no
sobre la primera y la última fila mostradas.

#### Scenario: Días recientes ordenados

- **WHEN** hay varios días en el resumen provisional
- **THEN** el día más reciente aparece en la primera fila y el más antiguo en la última

#### Scenario: Climatología ordenada

- **WHEN** hay varios días validados
- **THEN** el día más reciente aparece en la primera fila y el más antiguo en la última

#### Scenario: Periodo cubierto tras invertir

- **WHEN** las filas se muestran de más reciente a más antiguo
- **THEN** la etiqueta del periodo sigue mostrando el rango completo y el aviso de
  validación usa el día más reciente, no la última fila

#### Scenario: Sin días

- **WHEN** no hay días provisionales o validados
- **THEN** la tabla correspondiente no se muestra

### Requirement: Rejilla adaptable de la observación actual

La app SHALL presentar los datos de la observación actual (humedad, viento, racha,
precipitación, nieve, presión, visibilidad e insolación) en una rejilla de al menos dos
columnas en anchos de 320 dp o superiores, y de tres o cuatro columnas cuando el ancho lo
permita. Las etiquetas y los valores NO SHALL desbordar su celda.

#### Scenario: Móvil estrecho

- **WHEN** el ancho disponible para la tarjeta es de 320 dp
- **THEN** los datos se distribuyen en al menos dos columnas y todos siguen visibles

#### Scenario: Pantalla ancha

- **WHEN** el ancho disponible permite tres o cuatro columnas
- **THEN** la rejilla aprovecha el espacio sin dejar una única columna de datos

#### Scenario: Valor que no cabe

- **WHEN** una etiqueta o un valor es más ancho que su celda
- **THEN** se recorta con puntos suspensivos o se ajusta en varias líneas, sin desbordar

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
