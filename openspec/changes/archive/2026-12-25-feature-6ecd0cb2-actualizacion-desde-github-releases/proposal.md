# Proposal

Tipo de change: `feature` (declarado en `meta.yaml`). Plataformas: Android (aviso,
descarga e instalación), Linux y Windows (aviso con enlace). iOS y web no comprueban
actualizaciones. La retirada del token afecta a todas las compilaciones nativas.

## Why

TolochaMeteo se distribuye en GitHub Releases, pero la app instalada no sabe si hay una
versión más nueva: hay que enterarse por fuera, descargarla e instalarla a mano.

Además, el repositorio y sus releases son ahora públicos, y `release.yml` incrusta el
token familiar del servidor central en cada binario: cualquiera que descargue uno puede
extraerlo y usar el proxy. Hay que resolverlo antes de que la propia app reparta esos
binarios, por lo que el usuario ha decidido tratar ambas cosas en este mismo change.

## What Changes

- **BREAKING** Las releases nativas dejan de llevar el token familiar. Quien use el
  servidor central lo escribe una vez en Ajustes, como ya ocurre en la web.
- Sin token, las apps nativas funcionan como si no hubiera servidor: previsión por XML
  público y estaciones con la clave propia de AEMET, sin llamar al proxy.
- La CI impide que el token vuelva a las compilaciones, y se documenta cómo rotar el
  actual, que debe darse por comprometido.
- Comprobación de la última release estable al abrir la app, como mucho una vez cada
  24 horas y desactivable en Ajustes, y comprobación manual desde Acerca de.
- Aviso no bloqueante con «Ahora no» y «No avisar de esta versión».
- **Android**: descarga desde la app con progreso y cancelación, verificación SHA-256 y
  apertura del instalador del sistema.
- **Linux y Windows**: el aviso abre la página de la release en el navegador.

## Capabilities

### New Capabilities

- `actualizaciones`: comprobación automática y manual de la última release, aviso con
  descarte por versión, y descarga verificada e instalación en Android o enlace a la
  release en escritorio.

### Modified Capabilities

- `servidor-central`: los binarios publicados no incluyen el token y, sin él, las apps
  nativas no usan el servidor.
- `favoritos-configuracion`: Ajustes incorpora la preferencia de comprobación
  automática.

## Fuera de alcance

- Instalación silenciosa: Android siempre pide confirmación.
- Descarga o instalación desde la app en Linux y Windows.
- Actualizaciones en iOS (binario sin firmar) y web (imagen Docker).
- Comprobaciones con la app cerrada, descargas automáticas y reanudación de descargas.
- Canal beta, versiones anteriores, Play Store y notas de la versión dentro de la app.
- Cuentas, tokens por dispositivo o cambios en la autenticación del proxy.
- Borrar releases antiguas: rotar el token basta para inutilizar el que contienen.

## Impact

- **Código**: servicio, modelo y feature de actualizaciones; aviso en el shell; Ajustes,
  Acerca de y `ConfiguracionController`.
- **Android**: `REQUEST_INSTALL_PACKAGES`, un `FileProvider` y un canal nativo.
- **Dependencias directas nuevas**: `crypto` y `path_provider`, hoy ya transitivas.
- **CI**: `release.yml` sin `PROXY_TOKEN` y comprobación nueva en `verificar.sh`.
- **Red**: consulta a la API pública de GitHub, sin datos de la persona ni del uso.
- **Documentación**: `AGENTS.md`, `openspec/config.yaml`, `README.md`, `.env.example`,
  `docs/servidor-central.md` y `deploy/VPS.md`, que aún dice que el repo es privado.
- **Operación manual del usuario**: rotar el token en el VPS y borrar el secret de GitHub.
