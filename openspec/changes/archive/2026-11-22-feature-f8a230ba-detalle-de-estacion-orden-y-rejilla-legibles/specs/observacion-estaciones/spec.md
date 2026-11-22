# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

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
