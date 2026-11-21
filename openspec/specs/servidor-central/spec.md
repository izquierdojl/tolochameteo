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
- **THEN** el modo servidor está activo con `https://meteo.jlizquierdo.com` y solo
  falta pegar el token familiar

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

### Requirement: Token incluido en las compilaciones privadas

Las compilaciones nativas privadas SHALL incluir el token del proxy mediante
configuración de compilación (GitHub Secret `PROXY_TOKEN`), no en el código fuente, para
que la app funcione sin configuración manual. El token SHALL poder rotarse actualizando
el secreto y reconstruyendo.

#### Scenario: Primer arranque del APK privado

- **WHEN** el usuario instala el APK privado de la familia
- **THEN** la app ya apunta a `https://meteo.jlizquierdo.com` y lleva el token, sin
  pedir configuración

#### Scenario: Rotación del token

- **WHEN** se cambia el token en el servidor y en el secreto de GitHub
- **THEN** las compilaciones nuevas lo llevan y los dispositivos antiguos deben
  actualizarse o introducir el nuevo token en Ajustes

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
