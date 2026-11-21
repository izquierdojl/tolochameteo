# Spec Delta

## MODIFIED Requirements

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
