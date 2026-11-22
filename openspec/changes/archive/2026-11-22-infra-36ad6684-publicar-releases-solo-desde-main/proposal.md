# Proposal

## Why

Ahora cada fusión en `dev` dispara un release completo (APK, iOS, Linux, Windows y
Docker). Eso mezcla integración con publicación y hace que publicar sea pesado. El flujo
habitual es integrar en `dev` y publicar solo cuando se decide llevar `dev` a `main`.

## What Changes

- **CI**: se mantiene completa en `dev` (PRs y push) y en los PRs a `main` solo se
  ejecuta la calidad (formato, análisis, tests y commitlint), sin builds.
- **Preparar release**: `version.yml` se sustituye por `prepare-release.yml`, manual
  sobre `dev`. Espera la CI verde, analiza los commits desde el último tag, ejecuta el
  bump y crea el commit `chore(release): vX.Y.Z` **sin tag**.
- **Publicar**: `release.yml` se dispara al fusionar en `main`. Lee la versión, crea el
  tag `vX.Y.Z` sobre el commit de `main` (o reutiliza uno existente en ese mismo commit),
  construye y publica desde el tag y, al terminar, sincroniza `main` en `dev`.
- **Bump**: `scripts/bump.js` gana `--no-tag` para el flujo de preparación; los scripts
  manuales `release:*` siguen creando commit y tag para emergencias.
- **Gobernanza**: AGENTS.md, README, `openspec/config.yaml` y
  `scripts/check_openspec_config.sh` se actualizan al nuevo flujo.

## Capabilities

No hay cambios de comportamiento de la app. Es un change de infraestructura y
gobernanza; se marca `skip_specs: true`.

## Impact

- `.github/workflows/ci.yml`, `.github/workflows/release.yml`.
- `.github/workflows/version.yml` → `.github/workflows/prepare-release.yml`.
- `scripts/bump.js`.
- AGENTS.md, README.md, openspec/config.yaml y scripts/check_openspec_config.sh.
- Sin cambios en código Dart, dependencias ni en la app distribuida.

## Fuera de alcance

- Cambiar los artefactos, secretos, firmas o imágenes que se publican.
- Configurar branch protection o fusionar PRs automáticamente.
- Publicar desde `dev` o desde tags creados fuera de `main`.
- Cambiar el formato semver ni el número de versión actual.
