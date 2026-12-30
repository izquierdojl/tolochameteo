# Spec Delta

## ADDED Requirements

### Requirement: Municipio principal

La app SHALL considerar principal un único municipio favorito: el elegido por la persona
o, si no ha elegido, el primero de la lista. La elección SHALL guardarse solo en el
dispositivo y conservarse entre arranques.

#### Scenario: Sin elección previa

- **WHEN** hay municipios favoritos y no se ha elegido ninguno como principal
- **THEN** el principal es el primero de la lista

#### Scenario: Elegir otro municipio

- **GIVEN** dos o más municipios favoritos
- **WHEN** se pulsa la chincheta de uno que no es el principal
- **THEN** pasa a ser el único principal y sigue siéndolo tras reiniciar la app

#### Scenario: Un solo municipio

- **WHEN** hay un único municipio favorito
- **THEN** es el principal y su tarjeta no muestra la chincheta

#### Scenario: Quitar el principal de favoritos

- **WHEN** se quita de favoritos el municipio principal
- **THEN** pasa a serlo el primero de los municipios restantes, si queda alguno

#### Scenario: Elección guardada no válida

- **WHEN** la elección guardada no corresponde a ningún municipio favorito
- **THEN** la app arranca con normalidad y usa el primero de la lista
