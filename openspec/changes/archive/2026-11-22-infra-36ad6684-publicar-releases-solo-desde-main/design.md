# Design

## Context

Hoy `version.yml` corre en cada push a `dev`, espera la CI, hace bump, crea el tag en
`dev` y llama a `release.yml`. `main` solo se actualiza cuando se congela una versión,
así que los releases salen de `dev`. El repositorio permite merge, squash y rebase, por
lo que un tag creado en `dev` no necesariamente es alcanzable desde `main`. `release.yml`
construye desde `github.ref_name` y publica con `gh release create/upload`.

## Goals / Non-Goals

**Goals:**

- Separar integración (`dev`) de publicación (`main`).
- Que el tag de release viva en `main` y sea alcanzable desde la rama publicada.
- Evitar releases por cada merge en `dev` y mantener `dev` sincronizado tras publicar.
- Conservar los artefactos, secretos y nombres estables actuales.

**Non-Goals:**

- Cambiar los jobs de build, las imágenes o los checksums.
- Automatizar la fusión `dev → main` ni la creación de PRs.
- Cambiar el semver ni la versión actual.

## Decisions

1. **CI por rama.**
   - `ci.yml` sigue completo en PRs a `dev` y push a `dev`.
   - En PRs a `main` se ejecuta `calidad` (verificar.sh + commitlint), pero los jobs
     `android`, `web` y `linux` se omiten con `github.base_ref != 'main'`.
   - Así `main` tiene una comprobación ligera antes de fusionar y no se duplican builds.

2. **Preparar la versión en `dev`, sin tag.**
   - `prepare-release.yml` es `workflow_dispatch` y solo trabaja sobre `dev`.
   - Comprueba la CI del SHA actual (misma lógica que el antiguo `version.yml`).
   - Obtiene el último tag de `dev` y exige que sea ancestro de `HEAD`; si no, falla con
     un mensaje para sincronizar `main` en `dev`.
   - Analiza `ultimo_tag..HEAD` con `git log --no-merges`, ignorando `chore(release)` y
     `chore: sincroniza main en dev`.
   - Calcula el bump (`feat` → minor, `fix` → patch, breaking → major, resto → patch),
     ejecuta `node scripts/bump.js <bump> --no-tag` y empuja el commit a `dev`.
   - No crea tag ni llama a `release.yml`.

3. **Tag y publicación en `main`.**
   - `release.yml` se dispara con `push` a `main` y `workflow_dispatch`.
   - Un job `preparar` lee `pubspec.yaml`, calcula `vX.Y.Z` y:
     - si el tag no existe, lo crea sobre `HEAD` y lo empuja;
     - si el tag existe y apunta a `HEAD`, lo reutiliza (reintento);
     - si el tag existe en otro commit, falla: la versión ya está publicada y hay que
       preparar una nueva en `dev`.
   - Los jobs de build y publicación hacen checkout del tag y no de `main`, para que un
     reintento no construya commits posteriores. El job `docker`/`proxy` mantiene las
     etiquetas `latest`, versión y SHA del commit del tag.
   - El tag se crea en `main`, así que funciona con merge, squash o rebase.

4. **Sincronización `main → dev`.**
   - Tras el job `preparar`, un job `sincronizar` fusiona `origin/main` en `dev` con
     `--no-ff` si `dev` aún no lo contiene, y empuja.
   - El commit de sincronización es un merge y se ignora en el análisis del próximo bump.
   - Si hay conflicto, el job falla de forma visible; la release ya publicada no se
     deshace. La siguiente preparación de release se bloquea hasta resolverlo.

5. **`bump.js` con `--no-tag`.**
   - `--no-git` sigue sin tocar git; `--no-tag` crea el commit pero no el tag.
   - Los scripts `npm run release:*` mantienen el comportamiento actual (commit + tag)
     para una release manual de emergencia.

6. **Gobernanza.**
   - AGENTS.md §8/§9 y README describen el flujo nuevo.
   - `openspec/config.yaml` actualiza el párrafo de proceso y la guía de archivo.
   - `scripts/check_openspec_config.sh` comprueba las nuevas frases clave
     (`prepare-release.yml` y la publicación al fusionar en `main`) en lugar de la
     antigua «Cada fusión en dev dispara la versión».

## Risks / Trade-offs

- **Tag en `main`, no en `dev`** → es alcanzable desde la rama publicada con cualquier
  método de merge; `dev` lo recibe al sincronizar.
- **Sincronización con conflictos** → el release se publica igualmente; el job falla y
  hay que resolver `main → dev` a mano antes de la siguiente release.
- **Push directo a `dev` desde Actions** → requiere `contents: write`; si la protección
  de rama lo bloquea, el job de sincronización fallará y se documenta la resolución
  manual. La preparación de release ya exige que el tag sea ancestro de `dev`.
- **Push a `main` sin preparar versión** → `preparar` detecta que el tag de esa versión
  ya existe en otro commit y falla antes de construir nada.
- **Reintento de release** → `workflow_dispatch` reutiliza el tag si está en `HEAD`; si
  `main` avanzó, falla y obliga a preparar una nueva versión.
- **Primera release con el flujo nuevo** → el change debe fusionarse en `dev`, preparar
  una versión nueva (por ejemplo `0.5.0`) y luego abrir el PR a `main`; así el primer tag
  creado en `main` no choca con los tags antiguos de `dev`.

## Migration Plan

1. Fusionar el change en `dev` (queda disponible `prepare-release.yml`).
2. Ejecutar `prepare-release.yml` para crear el commit de versión nueva en `dev`.
3. Abrir y fusionar el PR `dev → main`; `release.yml` crea el tag en `main` y publica.
4. Verificar que `dev` recibió la sincronización y que el siguiente
   `prepare-release.yml` detecta el tag como ancestro.

Rollback: restaurar los workflows anteriores y el `version.yml` desde git; los tags y
releases ya publicados no se tocan.
