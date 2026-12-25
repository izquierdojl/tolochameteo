<p align="center">
  <img src="assets/branding/app_icon.png" width="96" alt="Icono de TolochaMeteo">
</p>

<h1 align="center">TolochaMeteo</h1>

<p align="center">
  La previsión de AEMET, clara y a un toque.
</p>

<p align="center">
  <a href="https://github.com/izquierdojl/tolochameteo/actions/workflows/ci.yml"><img src="https://github.com/izquierdojl/tolochameteo/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/izquierdojl/tolochameteo/releases"><img src="https://img.shields.io/github/v/release/izquierdojl/tolochameteo" alt="Release"></a>
  <a href="https://github.com/izquierdojl/tolochameteo/pkgs/container/tolochameteo"><img src="https://img.shields.io/badge/docker-ghcr.io%2Fizquierdojl%2Ftolochameteo-blue" alt="Docker"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="Licencia MIT"></a>
</p>

TolochaMeteo es una aplicación de meteorología para **Android, iOS, Linux y
Windows**, con una versión web en Docker. Consulta la previsión y los datos de las
estaciones de **AEMET** con una interfaz clara, guarda tus municipios y estaciones
favoritos y mira el tiempo de un vistazo.

<p align="center">
  <img src="docs/capturas/inicio.png" width="280" alt="Inicio de TolochaMeteo">
</p>

## Qué puedes hacer

- **Favoritos** de municipios y estaciones para tener lo importante siempre a mano.
- **Previsión de 7 días** con temperatura, sensación, viento, rachas,
  precipitación, nieve, humedad, cota de nieve, UV y el detalle por periodos.
- **Previsión de 48 horas** con gráfico de temperatura y precipitación y tabla
  completa.
- **Estaciones de AEMET**: última observación, evolución de las últimas horas y
  climatología de los últimos días, con un resumen provisional separado.
- **Avisos oficiales de AEMET**: nivel amarillo, naranja o rojo, zona, vigencia y
  detalle, filtrados por tus municipios y estaciones favoritos. Funcionan sin clave.
- **Notificaciones de avisos**: opcionales y locales, con nivel mínimo, avisos cercanos
  y comprobación en segundo plano en Android (iOS best effort). Sin push ni cuentas.
- **Mapas**: radar de lluvia de RainViewer, composición de radares de AEMET y
  enlaces a los mapas oficiales.
- **Búsqueda** por nombre, provincia, comunidad autónoma y **cerca de mí**.

## Capturas

| Inicio | Previsión de 7 días |
|:---:|:---:|
| <img src="docs/capturas/inicio.png" width="260" alt="Inicio"> | <img src="docs/capturas/prevision-7-dias.png" width="260" alt="Previsión de 7 días"> |

| Previsión por periodos | Previsión de 48 horas |
|:---:|:---:|
| <img src="docs/capturas/prevision-periodos.png" width="260" alt="Previsión por periodos"> | <img src="docs/capturas/prevision-48-horas.png" width="260" alt="Previsión de 48 horas"> |

| Detalle de estación | Mapa |
|:---:|:---:|
| <img src="docs/capturas/estacion.png" width="260" alt="Detalle de estación"> | <img src="docs/capturas/mapa.png" width="260" alt="Mapa"> |

## Descárgala

### Android

Descarga el APK de la última release:

<https://github.com/izquierdojl/tolochameteo/releases/latest/download/tolochameteo.apk>

Al estar fuera de Play Store, Android pedirá permitir la instalación desde el
navegador o el gestor de archivos.

A partir de ahí la app avisa cuando hay una versión nueva y, si quieres, la descarga,
la verifica y abre el instalador. Puedes comprobarlo a mano en **Ajustes → Acerca de**.

### Linux y Windows

- **Linux**: `tolochameteo-amd64.deb` (Debian/Ubuntu),
  `tolochameteo-x86_64.rpm` (Fedora/openSUSE),
  `tolochameteo-x86_64.flatpak` o `tolochameteo-linux-x86_64.tar.gz` (portátil).
- **Windows**: `tolochameteo-windows-x64.msi` (instalador) o
  `tolochameteo-windows-x64.zip` (portátil).

Todos los paquetes están en la [última release](https://github.com/izquierdojl/tolochameteo/releases)
con su checksum SHA-256. La app avisa de las versiones nuevas y abre su página de
descarga.

### iOS

Se publica `tolochameteo-ios-unsigned.zip`, un build **sin firmar**. Para
instalarlo en un dispositivo hay que firmarlo con Xcode y un perfil propio.

### Web con Docker

```bash
docker run --rm -p 8080:80 ghcr.io/izquierdojl/tolochameteo:latest
```

Abre <http://localhost:8080>. La imagen sirve la app web con nginx e incluye un
proxy de solo lectura hacia AEMET para evitar las restricciones CORS del
navegador; no hay backend de datos, cuentas ni telemetría.

## La clave de AEMET

La **previsión funciona sin clave** usando el XML público de AEMET. Para las
**estaciones**, la observación y la climatología necesitan una clave gratuita de
AEMET OpenData:

1. Solicítala en <https://opendata.aemet.es/centrodedescargas/altaUsuario>.
2. Pégala en **Ajustes → AEMET OpenData** y pulsa «Probar».
3. Se guarda solo en el dispositivo.

Si prefieres no repetir la clave en cada dispositivo, existe un **servidor
central opcional** para uso privado. Detalles en
[docs/servidor-central.md](docs/servidor-central.md).

## Privacidad

Sin cuentas, sin telemetría y sin servidores propios de datos. La clave de AEMET,
los favoritos y el tema se guardan en el dispositivo. La ubicación se solicita
solo al pulsar «Cerca de mí» y no se almacena. Las notificaciones de avisos se
generan en el dispositivo: no hay push ni se envían los favoritos a terceros.

En Android, Linux y Windows, la app consulta en GitHub si hay una versión nueva, como
mucho una vez al día y sin enviar tus datos. Puedes desactivarlo en Ajustes.

Las notificaciones pueden retrasarse. En iOS el sistema decide cuándo ejecutar la
comprobación y no se ejecuta con la app terminada; Linux, Windows y web solo
notifican mientras la app comprueba. La app no sustituye a los canales oficiales
de emergencia.

## Datos y atribución

- **AEMET**: © AEMET. Autorizado el uso de la información y su reproducción
  citando a AEMET como autora de la misma. Los avisos oficiales proceden del feed
  público CAP y del Plan Meteoalerta.
- **OpenStreetMap**: © OpenStreetMap contributors (ODbL).
- **RainViewer**: radar global de lluvia.
- Catálogo de municipios: INE/IGN a partir de `spanish-cities-info`.
- Catálogo de estaciones: inventario de AEMET OpenData.

Los mapas, la previsión y los avisos necesitan conexión. La app avisa de ello y
mantiene el resto de funciones operativas. Los avisos no sustituyen a los canales
oficiales de emergencia. Más detalle en [docs/datos.md](docs/datos.md).

## Licencia

El código de TolochaMeteo se distribuye bajo **licencia MIT**. Consulta
[LICENSE](LICENSE).

La licencia MIT cubre el código; los datos de AEMET, OpenStreetMap y RainViewer
mantienen sus propias condiciones y atribuciones. Las licencias de los paquetes
de Flutter y Dart están disponibles en **Acerca de → Licencias de software**.

## Documentación técnica

- [Índice de documentación](docs/README.md)
- [Arquitectura](docs/arquitectura.md)
- [Desarrollo y compilación](docs/desarrollo.md)
- [OpenSpec y flujo de cambios](docs/openspec.md)
- [CI/CD y releases](docs/ci-cd.md)
- [Servidor central](docs/servidor-central.md)
- [Datos y fuentes](docs/datos.md)

La constitución del proyecto, con las reglas de desarrollo, ramas y releases, está
en [AGENTS.md](AGENTS.md).
