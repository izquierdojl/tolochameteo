# iconos-aplicacion Specification

## Purpose

Garantiza que TolochaMeteo se reconoce por su icono de marca en cada plataforma, tanto en
los menús y accesos directos del sistema como en sus ventanas y dentro de la propia app.

## Requirements

### Requirement: Icono de marca reconocible
Todos los iconos publicados de la aplicación SHALL mostrar el sol, la nube y la lluvia de
la marca con sus colores en Android, iOS, Linux, Windows y web.

#### Scenario: Icono completo
- **GIVEN** cualquier icono de aplicación de 48 píxeles o más
- **WHEN** se compara con el SVG de marca
- **THEN** el sol se ve ocre, la nube clara y el fondo verde oscuro

#### Scenario: Icono adaptativo de Android
- **WHEN** Android dibuja el icono adaptativo
- **THEN** la nube, el sol y las gotas azules se distinguen sobre el fondo oscuro

#### Scenario: Icono dentro de la app
- **WHEN** el usuario abre Acerca de, con o sin conexión
- **THEN** se muestra el icono de marca correcto

### Requirement: Icono en el menú de Linux
Los paquetes `.deb`, `.rpm` y Flatpak SHALL instalar el icono en tamaños que el tema
`hicolor` declara, de modo que el escritorio lo encuentre por el nombre del lanzador.

#### Scenario: Instalación del paquete
- **GIVEN** un escritorio Linux con el tema `hicolor` estándar
- **WHEN** el usuario instala el `.deb`, el `.rpm` o el Flatpak y abre el menú
- **THEN** TolochaMeteo aparece con su icono y no con uno genérico

#### Scenario: Actualización desde una versión anterior
- **GIVEN** una versión anterior instalada con el `.deb` o el `.rpm`
- **WHEN** el usuario instala la nueva versión
- **THEN** el menú muestra una sola entrada de ese paquete, con su icono

### Requirement: Icono en la ventana de Linux
La ventana de la app SHALL asociarse al lanzador instalado por el paquete, para que el
escritorio muestre el icono de marca en la barra de título y en la barra de tareas.

#### Scenario: Sesión Wayland
- **GIVEN** la app instalada con el `.deb`, el `.rpm` o el Flatpak
- **WHEN** el usuario la abre en una sesión Wayland
- **THEN** la ventana y la barra de tareas muestran el icono de TolochaMeteo

#### Scenario: Sesión X11
- **GIVEN** la app instalada con el `.deb`, el `.rpm` o el Flatpak
- **WHEN** el usuario la abre en una sesión X11
- **THEN** la ventana y la barra de tareas muestran el icono de TolochaMeteo

#### Scenario: Ejecución sin instalar
- **WHEN** el usuario ejecuta la app desde el `tar.gz`, sin icono instalado en el sistema
- **THEN** la app arranca con normalidad aunque el escritorio use un icono genérico

### Requirement: Icono en Windows
La app SHALL mostrar el icono de marca en el ejecutable, la ventana, los accesos directos
y la lista de aplicaciones instaladas, con tamaños propios para las vistas pequeñas.

#### Scenario: Instalación con MSI
- **WHEN** el usuario instala el `.msi`
- **THEN** los accesos directos del menú Inicio y del escritorio muestran el icono
- **AND** la lista de aplicaciones instaladas también lo muestra

#### Scenario: Vistas pequeñas
- **WHEN** Windows muestra el icono a 16, 32 o 48 píxeles
- **THEN** usa una imagen incluida a ese tamaño

### Requirement: Detección de iconos defectuosos
La verificación del proyecto SHALL fallar si un icono versionado no muestra la marca o si
falta alguno de los tamaños que instalan los paquetes.

#### Scenario: Icono negro
- **WHEN** un icono versionado se sustituye por una imagen sin el sol o la nube
- **THEN** la verificación falla e indica el archivo afectado

#### Scenario: Tamaño ausente
- **WHEN** falta un tamaño requerido en Linux o en el icono de Windows
- **THEN** la verificación falla e indica el tamaño que falta
