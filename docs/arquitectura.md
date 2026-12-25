# Arquitectura

TolochaMeteo es una aplicación Flutter que consulta la previsión y la observación de
AEMET, con catálogos locales y una capa opcional de servidor privado. Esta página
resume cómo está organizada; la constitución completa está en
[AGENTS.md](../AGENTS.md).

## Stack

| Capa | Decisión |
|---|---|
| Framework | Flutter estable, versión fijada en CI (3.50.1). |
| Lenguaje | Dart estricto con `flutter_lints`; `dart format`. |
| Estado | `provider` con controladores `ChangeNotifier`. |
| Red | `http`; clientes AEMET inyectables. |
| Persistencia | `shared_preferences` para clave, tema y favoritos. |
| Catálogos | JSON locales en `assets/data/`. |
| Ubicación | `geolocator`, solo al pulsar «Cerca de mí». |
| Mapas | `flutter_map` + `latlong2`, OSM y RainViewer. |
| Gráficos | `fl_chart`. |
| Fechas y números | `intl` en español. |
| UI | Material 3 de Flutter 3.50 + `material_ui` y `cupertino_ui`. |

## Estructura

```text
lib/app/                 arranque, tema, shell y navegación
lib/core/api/             clientes HTTP y parsers de AEMET
lib/core/catalogos/       carga y búsqueda en los catálogos locales
lib/core/models/          modelos inmutables
lib/core/repositorios/    caché, fallback y composición de fuentes
lib/core/servicios/       ubicación, radar y actualizaciones
lib/core/utilidades/      formato, iconos, climatología y orden
lib/core/widgets/         widgets compartidos (estados, escena, viento, píldoras)
lib/features/<feature>/   data + ui de cada pantalla
server/                   proxy de solo lectura para AEMET
deploy/                   VPS, Docker Compose y Apache
packaging/                deb, rpm, Flatpak y MSI
scripts/                  gobernanza, cambios, versión y verificación
openspec/                 changes archivados, specs y configuración
```

## Capas y flujo de datos

```text
Pantalla (features/<feature>/ui)
        |
        v
Controlador (ChangeNotifier)
        |
        v
Repositorio (caché + fallback)
        |
        +--> AemetCliente (OpenData)
        +--> AemetXmlCliente (XML público)
        +--> AemetEltiempoCliente (resumen diario)
        |
        v
Parser tolerante --> Modelo inmutable --> UI
```

- Las pantallas no hacen peticiones ni cálculos de negocio: leen controladores.
- Los parsers son funciones puras y tolerantes a campos ausentes, UTF-8 e
  ISO-8859-1/15.
- Los repositorios deciden entre OpenData y XML público y aplican la caché.
- Los servicios de plataforma se inyectan para poder usar fakes en tests.

## Tema y widgets compartidos

El tema vive en `lib/app/theme/app_theme.dart` con la paleta pine/ochre/moss,
tipografía Inter y una extensión `ColoresMeteo` para temperatura, precipitación,
viento, avisos y radar. Los widgets no usan colores literales.

Widgets reutilizables:

- `EscenaCielo`: composición visual del cielo con sol, nube, lluvia, nieve,
  tormenta, niebla o noche.
- `FlechaViento`: flecha orientada según el rumbo y texto con dirección/velocidad.
- `PildoraDato` y `PildoraViento`: datos compactos en tarjetas y periodos.
- `RejillaDatosActuales`: rejilla adaptable de la observación actual.
- `EstadoVacio`, `EstadoError`, `EstadoCargando` y `ChipFuente`.

## Fuentes y caché

| Dato | Fuente | Caché |
|---|---|---|
| Previsión diaria y horaria | OpenData o XML público | 10 min |
| Observación de estación | OpenData (clave) | 5 min |
| Climatología validada | OpenData (clave) | 30 min |
| Resumen diario provisional | web de AEMET (sin clave) | 10 min |
| Catálogos de municipios y estaciones | assets locales | en memoria |

Detalle de fuentes, unidades y atribuciones en [datos.md](datos.md).

## Privacidad y seguridad

- Sin cuentas, telemetría ni backend de datos.
- La clave de AEMET, los favoritos y el tema se guardan en el dispositivo.
- La ubicación se pide solo al pulsar «Cerca de mí» y no se almacena.
- El servidor central es opcional: guarda la clave y exige un token familiar; el
  dispositivo solo conoce la URL y el token. Ver
  [servidor-central.md](servidor-central.md).
- Los mapas son opcionales; la previsión y las estaciones funcionan sin ellos.

## Pruebas

- Tests unitarios de parsers, catálogo, caché, climatología y formato.
- Widget tests de estados clave, tarjetas, tablas y rejillas.
- `flutter analyze` y `flutter test` deben estar en verde antes de archivar un
  change.

Ver [desarrollo.md](desarrollo.md) para los comandos.
