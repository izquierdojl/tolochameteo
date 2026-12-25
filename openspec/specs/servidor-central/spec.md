# servidor-central Specification

## Purpose
Permite centralizar la clave de AEMET en un servidor propio para que los dispositivos
de una familia no tengan que guardarla, manteniendo la clave fuera de la app y de los
binarios.

## Requirements

### Requirement: Modo servidor central en la app

La app SHALL permitir activar un servidor central con una URL y un token familiar,
guardarlos en el dispositivo y usarlos en lugar de la clave local de AEMET.

#### Scenario: Activar el servidor

- **WHEN** el usuario introduce `https://meteo.jlizquierdo.com` y un token válido y pulsa
  «Probar servidor»
- **THEN** la app comprueba la conexión y muestra un mensaje de éxito si el servidor y
  la clave de AEMET responden

#### Scenario: Desactivar el servidor

- **WHEN** el usuario desactiva el modo servidor
- **THEN** la app vuelve a usar la clave local si existe, sin borrar la URL ni el token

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

### Requirement: La clave de AEMET no viaja a los dispositivos en modo servidor

En modo servidor la app SHALL enviar las consultas al proxy con `X-Tolocha-Token` y
SHALL NOT enviar ni almacenar la clave de AEMET en el dispositivo.

#### Scenario: Consulta de estación

- **WHEN** el usuario abre una estación con el modo servidor activo
- **THEN** la petición va al servidor con el token y el proxy añade la clave de AEMET

#### Scenario: Token incorrecto

- **WHEN** el token no coincide con el del servidor
- **THEN** la app muestra un error específico de token y no uno de clave de AEMET

### Requirement: El servidor y el tráfico usan HTTPS

La app SHALL rechazar URLs de servidor que no sean HTTPS salvo `localhost` para
desarrollo. El despliegue SHALL redirigir HTTP a HTTPS, usar HSTS y mantener los
contenedores escuchando solo en loopback.

#### Scenario: URL HTTP remota

- **WHEN** el usuario escribe `http://meteo.jlizquierdo.com` en Ajustes
- **THEN** la app lo rechaza y pide una URL HTTPS

#### Scenario: Acceso HTTP

- **WHEN** un cliente visita `http://meteo.jlizquierdo.com`
- **THEN** Apache lo redirige a HTTPS

### Requirement: Proxy de solo lectura y autenticado

El proxy SHALL permitir solo `GET`/`HEAD` a las rutas AEMET acordadas, SHALL exigir el
token en `/aemet-api` y `/aemet-sh` y SHALL NOT registrar la clave ni las query strings.

#### Scenario: Sin token

- **WHEN** se llama a `/aemet-api/...` sin `X-Tolocha-Token`
- **THEN** el proxy responde 401 y no contacta con AEMET

#### Scenario: Ruta no permitida

- **WHEN** se llama a una ruta fuera de `/aemet-*`
- **THEN** el proxy responde 404 y no reenvía la petición

### Requirement: Compatibilidad con la web en el mismo origen

La app web servida por el mismo dominio SHALL usar rutas relativas `/aemet-*`,
activar el modo servidor automáticamente y pedir solo el token familiar.

#### Scenario: Web en meteo.jlizquierdo.com

- **WHEN** el usuario abre la web y pega el token en Ajustes
- **THEN** las consultas van a `/aemet-api` en el mismo origen y Apache las reenvía al
  proxy

### Requirement: Fallback de previsión

La previsión SHALL seguir intentando el XML público de AEMET si el servidor central o
OpenData fallan, y SHALL mostrar la fuente usada.

#### Scenario: Servidor caído

- **WHEN** el proxy no responde al consultar la previsión
- **THEN** la app muestra la previsión por XML público o un error accionable si tampoco
  hay conexión

### Requirement: Despliegue privado seguro

El despliegue SHALL documentar HTTPS, token largo y rotable, `.env` con permisos
restringidos y puertos Docker en loopback.

#### Scenario: Rotar el token

- **WHEN** se cambia `PROXY_TOKEN` en el servidor y se reinicia el proxy
- **THEN** los dispositivos con el token antiguo dejan de acceder y deben actualizarlo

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
