# favoritos-configuracion Specification

## Purpose
Permite que cada persona guarde los municipios y estaciones que le interesan y que la
app recuerde su clave de AEMET y su tema entre arranques, sin cuentas ni servidores.

## Requirements

### Requirement: Favoritos persistentes de municipios y estaciones

La app SHALL permitir añadir y quitar municipios y estaciones de favoritos desde las
pantallas de previsión, estaciones, explorar e inicio, y SHALL conservarlos entre
arranques en el dispositivo.

#### Scenario: Añadir un municipio

- **WHEN** el usuario pulsa la estrella de un municipio que no es favorito
- **THEN** el municipio aparece en Inicio y en el selector de Previsión, y la estrella
  pasa a estar rellena

#### Scenario: Quitar una estación

- **WHEN** el usuario pulsa la estrella de una estación favorita
- **THEN** la estación desaparece de Inicio y deja de consultarse, sin afectar a los
  demás favoritos

#### Scenario: Reinicio de la app

- **WHEN** el usuario cierra y vuelve a abrir la app
- **THEN** los favoritos siguen ahí, sin duplicados ni entradas corruptas que impidan
  arrancar

### Requirement: Clave de AEMET local

La app SHALL permitir guardar, mostrar u ocultar y probar una clave de AEMET OpenData.
La clave SHALL guardarse solo en el dispositivo, SHALL usarse solo para llamar a AEMET y
SHALL poder eliminarse.

#### Scenario: Guardar una clave válida

- **WHEN** el usuario pega una clave y pulsa «Probar»
- **THEN** la app llama a AEMET y muestra un mensaje de éxito si responde correctamente

#### Scenario: Clave inválida

- **WHEN** AEMET rechaza la clave
- **THEN** la app muestra un mensaje en español y mantiene la previsión por XML público

#### Scenario: Sin clave

- **WHEN** el usuario abre Estaciones sin haber configurado clave
- **THEN** la app explica que la clave es gratuita y ofrece abrir Ajustes, sin bloquear
  la previsión ni los mapas

### Requirement: Tema claro, oscuro o del sistema

La app SHALL ofrecer tema sistema, claro y oscuro, aplicar el cambio de inmediato y
recordarlo entre arranques.

#### Scenario: Cambio a oscuro

- **WHEN** el usuario elige «Oscuro» en Ajustes
- **THEN** toda la app cambia al tema oscuro y mantiene la paleta pine/ochre/moss

### Requirement: Acerca de y atribuciones

La app SHALL mostrar la versión instalada, la política de privacidad y la atribución de
AEMET, OpenStreetMap y RainViewer, con enlaces externos y licencias de software.

#### Scenario: Abrir Acerca de

- **WHEN** el usuario entra en Ajustes → Acerca de TolochaMeteo
- **THEN** ve la versión, las fuentes de datos y los enlaces de atribución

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
