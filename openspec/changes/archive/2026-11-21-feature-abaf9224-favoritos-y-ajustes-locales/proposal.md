# Proposal

## Why

La app necesita recordar qué municipios y estaciones interesan a cada persona, y
guardar la clave gratuita de AEMET y el tema sin cuentas ni servidores. Sin favoritos,
cada consulta empieza desde cero y la previsión/observación no tienen un punto de
entrada claro.

## What Changes

- Favoritos de **municipios** (previsión) y **estaciones** (observación), con alta y
  baja desde Explorar, Previsión, Estaciones e Inicio.
- Persistencia local en `shared_preferences` (JSON versionado), tolerante a datos
  corruptos y sin duplicados.
- Pantalla de **Ajustes**: clave de AEMET OpenData (guardar, ocultar/mostrar y probar),
  enlace para solicitarla, tema sistema/claro/oscuro, fuentes y atribuciones.
- Pantalla **Acerca de**: versión, privacidad, AEMET/OSM/RainViewer y licencias.
- Inicio con tarjetas de favoritos y resumen de previsión/observación cuando hay datos.
- Estado de «sin clave» explicado para estaciones; la previsión sigue funcionando.

## Capabilities

### New Capabilities

- `favoritos-configuracion`: alta/baja y persistencia de favoritos, clave de AEMET
  local, tema y pantallas de ajustes/acerca de.

### Modified Capabilities

_(ninguna)_

## Impact

- `lib/features/favoritos`, `lib/features/configuracion`, `lib/features/inicio` y
  `lib/main.dart`.
- `shared_preferences`; no se añaden permisos ni servicios.
- La clave nunca se publica ni se envía a servidores propios: solo viaja a AEMET.
- Atribución y privacidad visibles en Ajustes y Acerca de.

## Fuera de alcance

- Sincronización de favoritos entre dispositivos o cuentas.
- Notificaciones, widgets o accesos directos del sistema.
- Selección de unidades o idioma distinta del español.
