# Design

## Context

Motivación en `proposal.md`. Comprobado en el repositorio y en un Debian con KDE/Wayland:

- `app_icon.png` tiene una media de color de 0,0015 sobre 1. Inkscape 1.4 dibuja bien el
  mismo SVG; el renderizador interno de ImageMagick pierde los degradados. En
  `app_icon_foreground.png` se pierde el azul del trazo de las gotas.
- `index.theme` de `hicolor` 0.18 declara `512x512/apps` y `scalable/apps`, no `1024x1024`.
  GTK no encuentra `tolochameteo`, pero sí `com.izquierdojl.tolochameteo` del Flatpak.
- El runner de Linux fija `prgname` y `application-id` a `com.izquierdojl.tolochameteo`.
- `flutter_launcher_icons` se retiró de `dev_dependencies` (`88583c5`), pero siguen su
  configuración en `pubspec.yaml` y su comando en el README de marca.
- `app_icon.ico` contiene una sola imagen de 256 px a 16 bits por canal.

No comprobado: el icono de la ventana con la app abierta y el aspecto en Windows.

## Goals / Non-Goals

**Goals:** una única fuente (el SVG), generación reproducible y prueba sin herramientas
gráficas en la CI.

**Non-Goals:** generar iconos durante el build; los resultados se versionan.

## Decisions

### 1. Script propio con Inkscape
`scripts/generar_iconos.sh` dibuja con Inkscape cada PNG a su tamaño final. ImageMagick solo
se usa sobre imágenes ya dibujadas: 8 bits por canal, composición y montaje del `.ico`.
Si falta Inkscape, el script termina con un mensaje claro; nunca recurre a `convert`.

Alternativas: `rsvg-convert` es válido, pero no está instalado en el equipo de desarrollo;
recuperar `flutter_launcher_icons` añade una dependencia, no cubre Linux y genera un `.ico`
de un solo tamaño.

Se elimina el bloque `flutter_launcher_icons` de `pubspec.yaml` y el script asume sus valores
(fondo `#08100B`, margen adaptativo del 16 %).

### 2. Fondo completo en iOS y en los iconos `maskable`
iOS no admite transparencia y los `maskable` se recortan. El script los compone sobre
`#08100B`, para que las esquinas no salgan blancas ni transparentes.

### 3. Identificador único en Linux
El lanzador y el icono de `.deb` y `.rpm` pasan a `com.izquierdojl.tolochameteo`, igual que en
el Flatpak. El ejecutable sigue siendo `tolochameteo`. Wayland relaciona la ventana con el
lanzador por ese nombre; en X11 se añade `gtk_window_set_default_icon_name(APPLICATION_ID)`.

Alternativa descartada: cambiar `APPLICATION_ID` a `tolochameteo`, porque rompería el Flatpak
y movería el directorio de datos con los favoritos.

### 4. Tamaños
Linux: 16, 32, 48, 64, 128, 256 y 512 px, más el SVG en `scalable/apps`, en
`packaging/linux/iconos/`. Se deja de instalar 1024. El Flatpak conserva 512 px.
Windows: 16, 24, 32, 48, 64, 128 y 256 px en un único `.ico`.

### 5. Accesos directos del MSI
Se quita `Icon` de los dos `Shortcut`: no son anunciados, así que Windows usa el icono del
propio ejecutable. El recurso `AppIcon` pasa a `AppIcon.ico` y queda solo para
`ARPPRODUCTICON`. Evita la regla de Microsoft que exige que la extensión del icono de un
acceso directo coincida con la de su destino.

### 6. Prueba en Dart
`test/iconos_plataforma_test.dart` decodifica los PNG con `dart:ui` y compara puntos conocidos
(sol, nube, gotas y fondo) con tolerancia. Por debajo de 48 px comprueba solo la luminosidad
media. Lee la cabecera del `.ico` para obtener tamaños y profundidad. También comprueba que
el workflow y el spec de RPM instalan todos los tamaños y que los nombres coinciden con
`APPLICATION_ID`. Se ejecuta con `npm run verify`, sin Inkscape ni dependencias nuevas.

## Risks / Trade-offs

- [Lanzadores anclados con el nombre anterior dejan de funcionar] → Se indica en
  `packaging/README.md`; basta con anclarlos de nuevo.
- [Con `.deb` y Flatpak a la vez, ambos comparten identificador] → El escritorio mostrará una
  sola entrada. Se documenta que conviene usar un único formato.
- [Cachés de iconos en Windows, Android o KDE muestran el icono antiguo] → Se comprueba con
  una sesión nueva antes de dar el fallo por persistente.
- [Windows, iOS y RPM no se prueban en el equipo de desarrollo] → Pruebas automáticas sobre
  los archivos y revisión manual con la primera release.

## Migration Plan

Se publica con la siguiente release. `dpkg` y `rpm` retiran los archivos antiguos al
actualizar. Para volver atrás basta con revertir el commit.
