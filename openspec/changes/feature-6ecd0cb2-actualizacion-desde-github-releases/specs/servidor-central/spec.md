# Spec Delta

## MODIFIED Requirements

### Requirement: Servidor por defecto

La app SHALL usar `https://meteo.jlizquierdo.com` como URL por defecto del servidor
central en las compilaciones nativas y SHALL permitir cambiarla o desactivarla. En la
web servida por ese dominio SHALL usar el mismo origen.

#### Scenario: Primer arranque nativo

- **WHEN** el usuario abre la app por primera vez y el servidor está desplegado
- **THEN** la URL `https://meteo.jlizquierdo.com` aparece ya propuesta en Ajustes y, para
  usar el servidor, solo falta escribir el token familiar

#### Scenario: Web en el dominio

- **WHEN** el usuario abre `https://meteo.jlizquierdo.com`
- **THEN** la app usa rutas relativas del mismo origen y pide el token

## ADDED Requirements

### Requirement: Binarios publicados sin token

Los binarios y las imágenes publicados SHALL NOT contener el token familiar. La
integración continua SHALL fallar si el flujo de publicación vuelve a incorporarlo.

#### Scenario: Release pública

- **WHEN** se publica una release nativa
- **THEN** ninguno de sus binarios contiene el token familiar

#### Scenario: Regresión en el flujo de publicación

- **WHEN** un cambio vuelve a pasar el token a una compilación publicada
- **THEN** la verificación de la CI falla e indica el motivo

### Requirement: Funcionamiento nativo sin token

Sin token familiar, las apps nativas SHALL comportarse como si el servidor central no
estuviera configurado y SHALL NOT enviarle peticiones. SHALL usar la clave local de
AEMET si existe.

#### Scenario: Instalación nueva sin token ni clave

- **WHEN** el usuario instala la app y abre una previsión y una estación
- **THEN** la previsión se obtiene del XML público y Estaciones explica que puede usar una
  clave gratuita de AEMET o el token de un servidor central, con acceso a Ajustes

#### Scenario: Sin token pero con clave propia

- **WHEN** el usuario guarda una clave válida de AEMET y no ha escrito ningún token
- **THEN** las estaciones se consultan directamente a AEMET sin tener que desactivar el
  servidor

#### Scenario: Token escrito después

- **WHEN** el usuario guarda un token válido con el servidor activo
- **THEN** las consultas pasan a usar el servidor sin reiniciar la app

#### Scenario: Probar el servidor sin token

- **WHEN** el usuario pulsa «Probar servidor» sin haber escrito un token
- **THEN** la app indica que falta el token y no hace ninguna petición

### Requirement: Continuidad al dejar de incluir el token

Al actualizar desde una versión con token incluido, la app SHALL conservar el token
guardado en Ajustes, la clave local y los favoritos. Si el token solo estaba en el
binario anterior, SHALL pedirlo donde haga falta.

#### Scenario: Token guardado en el dispositivo

- **WHEN** se actualiza una app cuyo token estaba guardado en Ajustes
- **THEN** sigue usando ese token sin intervención del usuario

#### Scenario: Token que solo estaba en el binario

- **WHEN** se actualiza una app que nunca guardó el token
- **THEN** la previsión sigue por XML público y Estaciones pide el token o una clave

#### Scenario: Token rotado

- **WHEN** el servidor rechaza un token antiguo guardado en el dispositivo
- **THEN** la app muestra el error específico de token y permite cambiarlo en Ajustes

## REMOVED Requirements

### Requirement: Token incluido en las compilaciones privadas

**Reason**: El repositorio y las releases son públicos, así que un token incrustado en los
binarios está al alcance de cualquiera.

**Migration**: Cada dispositivo guarda el token una vez en Ajustes → Servidor central. El
token publicado hasta ahora se sustituye por uno nuevo en el servidor, que no se guarda
en GitHub.
