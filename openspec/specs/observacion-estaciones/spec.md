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
gráfico de temperatura y precipitación.

#### Scenario: Serie horaria

- **WHEN** AEMET devuelve varias horas
- **THEN** la app muestra la serie ordenada y la hora local de cada observación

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
