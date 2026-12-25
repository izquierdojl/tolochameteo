# actualizaciones Specification

## Purpose

Permite saber desde la propia app si hay una versión más nueva de TolochaMeteo en GitHub
Releases e instalarla en Android, o llegar a su descarga en Linux y Windows.

## Requirements

### Requirement: Comprobación automática al abrir

En Android, Linux y Windows, la app SHALL consultar la última release al arrancar si la
preferencia está activada y han pasado al menos 24 horas desde la última consulta con
respuesta válida. La consulta SHALL NOT retrasar el arranque ni mostrar errores.

#### Scenario: Hay una versión nueva

- **WHEN** la app arranca, toca comprobar y la última release es mayor que la instalada
- **THEN** se muestra el aviso de versión disponible

#### Scenario: Comprobación reciente

- **WHEN** la app arranca antes de 24 horas desde la última consulta válida
- **THEN** no consulta GitHub

#### Scenario: Sin conexión

- **WHEN** la consulta automática falla o agota el tiempo de espera
- **THEN** la app sigue con normalidad, no muestra error y lo reintenta en el siguiente
  arranque

### Requirement: Comprobación manual

En Android, Linux y Windows, Acerca de SHALL ofrecer «Comprobar actualizaciones», sin
depender de la preferencia ni del límite de 24 horas, y SHALL mostrar carga y resultado.

#### Scenario: Versión disponible

- **WHEN** el usuario comprueba y hay una versión mayor
- **THEN** se muestra la versión y la acción de su plataforma, aunque la hubiera descartado

#### Scenario: Al día

- **WHEN** el usuario comprueba y no hay una versión mayor
- **THEN** se muestra «Ya tienes la última versión»

#### Scenario: Fallo de la consulta

- **WHEN** no hay red, GitHub limita las peticiones o responde algo no válido
- **THEN** se muestra un mensaje en español y se puede reintentar

### Requirement: Selección de la versión

La app SHALL ofrecer solo releases estables cuya versión `mayor.menor.parche` sea
estrictamente mayor que la instalada, sin tener en cuenta el número de build. En Android
SHALL exigir además que la release incluya el APK y su huella SHA-256.

#### Scenario: Comparación numérica

- **WHEN** la instalada es `0.9.2` y la última release es `v0.10.0`
- **THEN** se ofrece la actualización

#### Scenario: Misma versión o anterior

- **WHEN** la última release es igual o menor que la instalada
- **THEN** no se ofrece nada

#### Scenario: Release sin APK verificable

- **WHEN** la release no incluye el APK o su huella
- **THEN** Android no ofrece instalarla y la comprobación manual indica que no está
  disponible

### Requirement: Aviso no bloqueante

El aviso SHALL mostrar la versión y las acciones «Actualizar» en Android o «Ver descarga»
en escritorio, «Ahora no» y «No avisar de esta versión», sin impedir usar la app. En
Android SHALL mostrar también el tamaño de la descarga.

#### Scenario: Ahora no

- **WHEN** el usuario pulsa «Ahora no»
- **THEN** el aviso se oculta durante esa sesión

#### Scenario: No avisar de esta versión

- **WHEN** el usuario descarta `v0.11.0`
- **THEN** no se vuelve a avisar de `v0.11.0`, pero sí de una versión posterior

#### Scenario: Aviso pendiente en otro arranque

- **WHEN** se detectó una versión no descartada y la app se reinicia antes de 24 horas
- **THEN** el aviso vuelve a mostrarse sin consultar GitHub

### Requirement: Descarga en Android

En Android, la app SHALL descargar el APK solo cuando el usuario lo pida, mostrando el
progreso y permitiendo cancelar. Si se cancela o falla, SHALL borrar el archivo parcial.

#### Scenario: Cancelar

- **WHEN** el usuario cancela la descarga
- **THEN** se detiene, se borra el archivo parcial y la app instalada no cambia

#### Scenario: Se pierde la conexión

- **WHEN** la descarga se interrumpe
- **THEN** se borra el archivo parcial y se muestra un error que permite reintentar

### Requirement: Integridad de la descarga

La app SHALL abrir el instalador solo si el SHA-256 del APK descargado coincide con la
huella publicada en la release.

#### Scenario: Huella distinta

- **WHEN** la huella no coincide
- **THEN** se borra el archivo, no se abre el instalador y se avisa del fallo

### Requirement: Instalación en Android

Con el APK verificado, la app SHALL abrir el instalador del sistema, que pide la
confirmación final. Si falta el permiso para instalar, SHALL explicarlo y abrir los
ajustes de Android. SHALL funcionar en todas las versiones de Android admitidas.

#### Scenario: Permiso concedido

- **WHEN** la app puede instalar paquetes y la descarga es válida
- **THEN** se abre el instalador del sistema

#### Scenario: Falta el permiso

- **WHEN** Android 8 o posterior no permite aún que la app instale paquetes
- **THEN** la app lo explica antes de descargar, abre los ajustes y permite reintentar

#### Scenario: Android 7

- **WHEN** se actualiza en Android 7.0 o 7.1
- **THEN** la app abre el instalador, que gestiona el permiso de orígenes desconocidos

#### Scenario: Instalación cancelada

- **WHEN** el usuario cancela en el instalador
- **THEN** la app instalada y sus datos siguen igual

### Requirement: Enlace en escritorio

En Linux y Windows, la app SHALL abrir en el navegador la página de la release en el
repositorio oficial y SHALL NOT descargar ni ejecutar instaladores.

#### Scenario: Ver la descarga

- **WHEN** el usuario pulsa «Ver descarga»
- **THEN** se abre la página de esa release en GitHub

#### Scenario: Navegador no disponible

- **WHEN** el sistema no puede abrir el enlace
- **THEN** la app muestra la dirección para copiarla

### Requirement: Plataformas sin actualización

En iOS y en la web, la app SHALL NOT consultar actualizaciones ni mostrar sus controles.

#### Scenario: iOS o web

- **WHEN** la app se ejecuta en iOS o en un navegador
- **THEN** no consulta GitHub ni muestra avisos o botones de actualización

### Requirement: Privacidad de la comprobación

La consulta SHALL NOT incluir favoritos, ubicación, clave de AEMET, token familiar ni
identificadores, y SHALL NOT hacerse con la app cerrada. Acerca de SHALL explicarla.

#### Scenario: Petición a GitHub

- **WHEN** la app consulta la última release o descarga el APK
- **THEN** la petición solo lleva cabeceras técnicas genéricas

#### Scenario: Texto de privacidad

- **WHEN** el usuario abre Acerca de en Android, Linux o Windows
- **THEN** el texto de privacidad menciona la consulta a GitHub y que se puede desactivar
