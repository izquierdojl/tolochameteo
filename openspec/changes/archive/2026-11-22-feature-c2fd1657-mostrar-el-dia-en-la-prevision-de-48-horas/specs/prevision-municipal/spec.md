# Spec Delta

## MODIFIED Requirements

### Requirement: Previsión horaria de 48 horas

La app SHALL mostrar la previsión hora a hora hasta 48 horas, con estado del cielo,
temperatura, sensación, humedad, precipitación, probabilidad, nieve, viento y racha, e
identificar el día al que pertenece cada hora.

#### Scenario: Gráfico y tabla

- **WHEN** el usuario cambia a la pestaña «48 horas»
- **THEN** ve un gráfico de temperatura y precipitación y una tabla con todas las horas y
  columnas, desplazable horizontalmente

#### Scenario: Días en la cabecera

- **WHEN** la serie horaria abarca dos días
- **THEN** la cabecera del bloque identifica el primer y el último día con su nombre y
  fecha, usando «Hoy» y «Mañana» cuando correspondan

#### Scenario: Cambio de día en la tabla

- **WHEN** la serie pasa de un día a otro a las 00:00
- **THEN** la fila de las 00:00 muestra visiblemente el día nuevo y las filas restantes
  de ese día no repiten la fecha

#### Scenario: Medianoche en el gráfico

- **WHEN** el gráfico cubre un cambio de día
- **THEN** el eje temporal marca la medianoche con la fecha del nuevo día
