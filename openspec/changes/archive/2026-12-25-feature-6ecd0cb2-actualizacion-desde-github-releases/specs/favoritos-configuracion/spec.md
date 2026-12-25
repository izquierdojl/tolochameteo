# Spec Delta

## ADDED Requirements

### Requirement: Preferencia de comprobación de actualizaciones

En Android, Linux y Windows, Ajustes SHALL ofrecer «Comprobar actualizaciones al abrir la
app», activada por defecto y recordada entre arranques.

#### Scenario: Primera instalación

- **WHEN** el usuario abre Ajustes por primera vez en Android, Linux o Windows
- **THEN** la preferencia aparece activada

#### Scenario: Desactivar la comprobación

- **WHEN** el usuario la desactiva y reinicia la app
- **THEN** sigue desactivada y no se consulta GitHub al arrancar

#### Scenario: iOS y web

- **WHEN** el usuario abre Ajustes en iOS o en la web
- **THEN** la preferencia no se muestra
