# Spec Delta

## ADDED Requirements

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
