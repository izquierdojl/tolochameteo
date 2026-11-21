# Design

## Contexto

El proyecto arranca de cero en `~/soft/tolochameteo`. Se adopta la Constitución de
`AGENTS.md` y la configuración personalizada de OpenSpec; el flujo de changes y el
versionado automático son parte de la infraestructura, no un extra.

## Decisiones

- **Flutter 3.50.1 / Dart 3.14** fijados en CI. `material_ui` y `cupertino_ui` sustituyen
  a las librerías Material/Cupertino de Flutter, que están deprecadas en esta versión.
- **Estructura**: `lib/app` (tema, shell), `lib/core` (api, catálogos, modelos,
  repositorios, servicios, utilidades, widgets) y `lib/features/<feature>` (data + ui).
- **Estado** con `provider`: controladores por capacidad, servicios inyectados y sin
  lógica de negocio en widgets.
- **Tema** pine/ochre/moss + Inter, con `ThemeExtension` para colores meteorológicos.
  Shell responsive: `NavigationDrawer` en móvil y menú permanente a partir de 900 px.
- **Catálogos** empaquetados en `assets/data` y generados por
  `scripts/generate_catalogs.py`; no se consultan en cada arranque.
- **CI** en GitHub Actions: gobernanza, formato, análisis, tests, commitlint y builds de
  comprobación Android/web/Linux; Windows en push a `dev`.
- **Versionado**: `version.yml` espera la CI verde del commit, calcula el bump desde el
  último tag, ejecuta `scripts/bump.js` y crea el tag; `release.yml` publica APK, iOS sin
  firmar, Linux, Windows e imagen Docker.
- **Docker**: build multi-stage con Flutter 3.50.1 y nginx. La web usa rutas
  `/aemet-api`, `/aemet-xml` y `/aemet-eltiempo`; nginx las reenvía a AEMET y no registra
  la clave. Sin este proxy el navegador no podría llamar a AEMET por CORS.
- **Gobernanza**: `new_change.sh` crea nombre `<tipo>-<id8>-<slug>` y `meta.yaml`;
  `check_changes.sh` y `check_openspec_config.sh` se ejecutan en CI. Los skills de
  OpenSpec se regeneran con `openspec update`, pero la configuración y las reglas viven
  en el repo y se re-aplican si un update las pisa.

## Riesgos

- AEMET puede cambiar el XML público o los endpoints internos del radar; la app tiene
  fallback y la UI muestra errores accionables.
- La imagen Docker necesita red para datos y proxy; se documenta que no es offline.
- iOS sin firma no se instala directamente; se publica como artefacto para firmar.

## Verificación

- `npm run verify` en verde.
- Build local de APK, Linux y web correctos.
- Imagen Docker construida y probada con `/healthz`, XML, timeline de radar e imagen PNG
  a través del proxy.
