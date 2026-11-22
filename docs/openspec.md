# OpenSpec

TolochaMeteo usa OpenSpec para que cada funcionalidad tenga una propuesta, un
contrato de comportamiento, un diseño y un plan de tareas antes de tocar código.
La constitución del proyecto está en [AGENTS.md](../AGENTS.md) y prevalece sobre
las costumbres de OpenSpec.

## Crear un change

```bash
scripts/new_change.sh <tipo> "<título>" [dev|feature]
```

Tipos: `feature`, `bug`, `docs`, `infra`, `refactor`, `test` y `chore`.

El script genera el nombre `<tipo>-<id8>-<slug>` (por ejemplo,
`feature-a3f9c21b-alta-favoritos`), llama a `openspec new change` y escribe
`meta.yaml` con:

- `tipo`, `id`, `titulo`, `autor` y `fecha`.
- `branch`: `dev` para trabajar directamente sobre integración o `feature` para
  crear `feature/<nombre>` y abrir un PR a `dev`.

No se crean directorios a mano: `scripts/check_changes.sh` valida la metadata en
CI y falla si falta.

## Artefactos

1. `proposal.md`: por qué, qué cambia, capacidades afectadas y qué queda fuera.
2. `specs/<capacidad>/spec.md`: requisitos con SHALL y escenarios WHEN/THEN.
3. `design.md`: decisiones técnicas, alternativas y riesgos.
4. `tasks.md`: tareas pequeñas con una verificación por tarea.

Los changes de documentación puro pueden declarar `skip_specs: true` en su
`.openspec.yaml` si no cambian comportamiento observable.

## Aplicar y archivar

- Implementa las tareas en orden y marca los checkboxes.
- Antes de archivar: `npm run verify` en verde y `git status` limpio de código y
  specs.
- Archiva con `openspec archive <change> -y`; mueve el change a
  `openspec/changes/archive/` y actualiza las specs principales.
- Commitea código y artefactos en la rama del change. No empieces el siguiente
  sin archivar el actual.

## Ramas y versión

- `main`: producción. `dev`: integración y destino de los PR.
- Cada fusión en `dev` está pensada para preparar una release.
- La versión se prepara desde `dev` con `prepare-release.yml`: espera CI verde,
  calcula el bump semver y crea `chore(release): vX.Y.Z` sin tag.
- Al fusionar `dev → main`, `release.yml` crea el tag `vX.Y.Z`, publica los
  artefactos y sincroniza `main` en `dev`.
- Reglas del bump: `feat`/`feature` → minor; `fix`/`bug` → patch;
  `BREAKING CHANGE` o `!` → major; el resto → patch.

El detalle de workflows y artefactos está en [ci-cd.md](ci-cd.md). La
configuración personalizada de OpenSpec está protegida por
`scripts/check_openspec_config.sh`; no la borres ni la regeneres a ciegas.
