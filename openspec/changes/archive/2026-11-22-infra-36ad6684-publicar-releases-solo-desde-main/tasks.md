# Tasks

## 1. Workflows

- [x] 1.1 Ajustar `ci.yml`: CI completa en PRs a `dev` y push a `dev`; en PRs a `main`
  solo `calidad` y commitlint, omitiendo `android`, `web` y `linux`; validar el YAML y
  revisar la matriz de disparadores
- [x] 1.2 Crear `prepare-release.yml` manual para `dev`: comprobación de CI verde, último
  tag ancestro de `HEAD`, análisis de commits sin merges ni commits de release,
  `bump.js --no-tag` y push a `dev`; eliminar `version.yml`; validar YAML y `bash -n`
- [x] 1.3 Retargetear `release.yml` a `push` en `main` y `workflow_dispatch`: job
  `preparar` que crea o reutiliza el tag en `HEAD`, build desde el tag, publicación y job
  de sincronización `main → dev`; validar YAML
- [x] 1.4 Añadir `--no-tag` a `scripts/bump.js` y probar el bump en una copia temporal
  con `--no-git` y en un repositorio temporal con `--no-tag`; comprobar `node --check`

## 2. Gobernanza

- [x] 2.1 Actualizar AGENTS.md §8/§9 y la sección CI/CD del README con el flujo
  `dev` integra / `main` publica
- [x] 2.2 Actualizar el párrafo de proceso y la guía de archivo de
  `openspec/config.yaml`, y las comprobaciones de `scripts/check_openspec_config.sh`;
  verificar con `npm run check:openspec`

## 3. Verificación

- [x] 3.1 Parsear los tres workflows YAML, ejecutar `bash -n` sobre los scripts tocados y
  `node --check scripts/bump.js`
- [x] 3.2 Simular el ciclo en un repositorio temporal: bump en `dev`, merge a `main`, tag
  en `main`, sincronización a `dev` y siguiente preparación; comprobar que no se repite
  el bump por el commit de sincronización
- [x] 3.3 Ejecutar `npm run verify` y comprobar formato, análisis, tests y checks de
  OpenSpec en verde

## Workflow follow-up

- Fusionar el change en `dev`, ejecutar `prepare-release.yml` para preparar la primera
  versión con el flujo nuevo y abrir el PR `dev → main`.
- Verificar el tag en `main`, el release y la sincronización de `dev`.
- Archivar el change tras la revisión.
