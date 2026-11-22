# notificaciones-avisos Specification

## Purpose
Notificaciones locales de avisos oficiales de AEMET para los favoritos, con permisos,
preferencias, deduplicación y comprobación en primer plano y, cuando la plataforma lo
permita, en segundo plano.

## Requirements

### Requirement: Activación y permiso del sistema

La app SHALL permitir activar o desactivar las notificaciones de avisos. Al activarlas
SHALL solicitar el permiso del sistema cuando la plataforma lo requiera y SHALL mostrar
si está concedido, denegado o bloqueado.

#### Scenario: Permiso concedido en Android 13 o superior

- **WHEN** el usuario activa las notificaciones y concede el permiso del sistema
- **THEN** la app queda preparada para mostrar notificaciones locales

#### Scenario: Permiso denegado

- **WHEN** el usuario deniega el permiso de notificaciones
- **THEN** la app mantiene las notificaciones desactivadas, explica cómo activarlas en
  los ajustes del sistema y no vuelve a pedir el permiso en cada arranque

#### Scenario: Permiso de iOS

- **WHEN** el usuario activa las notificaciones en iOS
- **THEN** la app solicita alertas, insignia y sonido y refleja el resultado

#### Scenario: Sin permiso, los avisos siguen en la app

- **WHEN** las notificaciones están desactivadas o bloqueadas
- **THEN** la sección de avisos y el resumen de Inicio siguen funcionando

### Requirement: Avisos que generan notificación

La app SHALL notificar solo avisos que afecten a favoritos, con nivel igual o superior al
mínimo configurado, cuando sean nuevos o suban de nivel. NO SHALL notificar la primera
sincronización, las bajadas de nivel ni las prórrogas.

#### Scenario: Aviso nuevo

- **WHEN** aparece un aviso que afecta a un favorito y supera el nivel mínimo
- **THEN** la app muestra una notificación local

#### Scenario: Subida de nivel

- **WHEN** un aviso ya conocido pasa de amarillo a naranja o de naranja a rojo
- **THEN** la app notifica la subida de nivel

#### Scenario: Bajada de nivel

- **WHEN** un aviso conocido baja de naranja a amarillo
- **THEN** la app actualiza la sección pero no muestra una notificación

#### Scenario: Prórroga sin cambio de nivel

- **WHEN** AEMET amplía la hora de fin de un aviso ya notificado sin cambiar el nivel
- **THEN** la app no repite la notificación

#### Scenario: Primera sincronización

- **WHEN** el usuario activa las notificaciones y la app hace la primera consulta
- **THEN** la app toma los avisos existentes como línea base y no los notifica uno a uno

#### Scenario: Varios favoritos en el mismo aviso

- **WHEN** un aviso afecta a varios favoritos
- **THEN** la app muestra una sola notificación para ese aviso

### Requirement: Nivel mínimo y alcance

La app SHALL permitir elegir el nivel mínimo de notificación (amarillo, naranja o rojo) y
si se notifican los avisos «cerca». Por defecto SHALL usar amarillo y solo los avisos
que contengan la coordenada del favorito.

#### Scenario: Valores por defecto

- **WHEN** el usuario activa las notificaciones por primera vez
- **THEN** el nivel mínimo es amarillo y los avisos «cerca» no generan notificación

#### Scenario: Nivel naranja o rojo

- **WHEN** el usuario elige naranja o rojo como nivel mínimo
- **THEN** los avisos amarillos se muestran en la app pero no generan notificación

#### Scenario: Notificar avisos cercanos

- **WHEN** el usuario activa la notificación de avisos «cerca»
- **THEN** también se notifican los avisos fuera del polígono pero dentro del radio

### Requirement: Deduplicación y estado local

La app SHALL mantener un estado local de avisos notificados por zona, fenómeno y
periodo, SHALL no repetir una notificación ya mostrada y SHALL depurar los periodos
caducados.

#### Scenario: Comprobación repetida

- **WHEN** la app vuelve a consultar el mismo aviso sin cambios
- **THEN** no muestra otra notificación

#### Scenario: Nuevo periodo

- **WHEN** el mismo fenómeno y zona empieza un periodo nuevo con otra hora de inicio
- **THEN** la app lo considera un aviso nuevo y puede notificarlo

#### Scenario: Estado caducado

- **WHEN** un periodo ya no aparece en el feed porque ha terminado
- **THEN** la app elimina su estado para no bloquear futuras notificaciones

### Requirement: Comprobación en primer plano

La app SHALL comprobar avisos al abrir, al volver a primer plano y al refrescar, y SHALL
notificar los cambios detectados sin bloquear la interfaz.

#### Scenario: Apertura de la app

- **WHEN** el usuario abre la app con notificaciones activas
- **THEN** la app consulta los avisos y notifica los nuevos o escalados

#### Scenario: Vuelta a primer plano

- **WHEN** la app vuelve del segundo plano
- **THEN** comprueba si han pasado los avisos y actualiza las notificaciones

#### Scenario: Error de consulta

- **WHEN** falla la consulta de avisos
- **THEN** la app no inventa una notificación y muestra el error en la sección

### Requirement: Comprobación en segundo plano

Cuando el usuario lo active, la app SHALL comprobar avisos en segundo plano en Android
con WorkManager y en iOS con BGAppRefresh best effort. NO SHALL prometer ejecución
puntual ni funcionamiento con la app cerrada en iOS, Linux, Windows o web.

#### Scenario: Android con segundo plano activo

- **WHEN** el usuario activa el segundo plano en Android
- **THEN** la app registra una tarea periódica de unos 30 minutos con WorkManager y
  notifica los avisos nuevos o escalados

#### Scenario: iOS con segundo plano activo

- **WHEN** el usuario activa el segundo plano en iOS
- **THEN** la app registra BGAppRefresh y explica que el sistema decide cuándo ejecutarla

#### Scenario: Plataforma sin segundo plano fiable

- **WHEN** el usuario está en Linux, Windows o web
- **THEN** la app no ofrece un segundo plano que no puede garantizar y mantiene la
  comprobación al abrir o refrescar

#### Scenario: Segundo plano desactivado

- **WHEN** el usuario desactiva el segundo plano
- **THEN** la app cancela la tarea registrada y deja de comprobar con la app cerrada

#### Scenario: Sin red en segundo plano

- **WHEN** la comprobación en segundo plano no puede consultar AEMET
- **THEN** no genera una notificación falsa y lo reintenta en la siguiente ejecución

### Requirement: Contenido y apertura de la notificación

La notificación SHALL indicar el nivel, el fenómeno, la zona y al menos un favorito
afectado. Al pulsarla SHALL abrir la sección Avisos en el aviso correspondiente.

#### Scenario: Contenido de la notificación

- **WHEN** la app notifica un aviso naranja por costeros que afecta a Santander
- **THEN** la notificación muestra el nivel naranja, el fenómeno, la zona y Santander

#### Scenario: Pulsar la notificación

- **WHEN** el usuario pulsa la notificación
- **THEN** la app abre la sección Avisos y muestra el detalle del aviso

#### Scenario: Aviso ya no activo

- **WHEN** el usuario pulsa una notificación cuyo aviso ya ha caducado
- **THEN** la app muestra un mensaje de aviso finalizado con acceso a la sección

### Requirement: Ajustes persistentes

La app SHALL ofrecer ajustes para activar notificaciones, elegir el nivel mínimo, el
radio de avisos cercanos y el segundo plano, y SHALL conservarlos entre arranques.

#### Scenario: Cambiar el nivel mínimo

- **WHEN** el usuario cambia el nivel mínimo en Ajustes
- **THEN** el cambio se aplica a la siguiente comprobación y se conserva al reiniciar

#### Scenario: Desactivar notificaciones

- **WHEN** el usuario desactiva las notificaciones
- **THEN** la app deja de mostrar notificaciones nuevas y cancela las tareas de segundo
  plano

#### Scenario: Estado del permiso

- **WHEN** el usuario abre los ajustes de avisos
- **THEN** ve si el permiso está concedido, denegado o bloqueado y qué puede hacer

### Requirement: Privacidad y límites

Las notificaciones SHALL generarse en el dispositivo. La app SHALL NOT usar push,
cuentas, telemetría ni enviar los favoritos, y SHALL explicar que no sustituyen a los
canales oficiales de emergencia.

#### Scenario: Notificación local

- **WHEN** la app notifica un aviso
- **THEN** la notificación se genera en el dispositivo sin pasar por un servidor de push

#### Scenario: Sin cuentas ni telemetría

- **WHEN** el usuario utiliza las notificaciones
- **THEN** no se crea ninguna cuenta ni se envía información de uso

#### Scenario: Aviso de seguridad

- **WHEN** el usuario consulta los ajustes o el detalle de un aviso
- **THEN** la app indica que las notificaciones pueden retrasarse y que debe consultar
  los canales oficiales de emergencia

### Requirement: Comportamiento por plataforma

La app SHALL ofrecer notificaciones locales en Android e iOS; en Linux y Windows serán
best effort; en web solo con la página abierta y permiso explícito. Las limitaciones
SHALL explicarse en Ajustes.

#### Scenario: Android

- **WHEN** el usuario activa las notificaciones en Android
- **THEN** la app usa el canal de notificaciones del sistema y permite el segundo plano

#### Scenario: iOS

- **WHEN** el usuario activa las notificaciones en iOS
- **THEN** la app usa las notificaciones locales y el segundo plano best effort

#### Scenario: Linux o Windows

- **WHEN** el usuario activa las notificaciones en escritorio
- **THEN** la app intenta la notificación local y no promete comprobación con la app
  cerrada

#### Scenario: Web

- **WHEN** el usuario activa las notificaciones en la web
- **THEN** la app pide permiso tras una acción del usuario y solo notifica mientras la
  página está abierta
