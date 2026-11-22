# Verificación

Fecha: 2026-11-22.

## Consulta real a AEMET

Se ejecutó un script temporal con el cliente y el repositorio reales:

- Feed de España: 41 avisos.
- Estado completo: `Z_CAP_C_LEMM_20261122080229_AFAE.tar.gz`.
- Primer aviso comprobado: «Costa - Sierra Tramontana», nivel amarillo, del
  22-11-2026 09:00 al 23-11-2026 03:59 (hora local).
- Polígono del aviso: 15 puntos.
- Total de avisos en España: 41.
- Coincidencias con dos favoritos de prueba: 2.
  - «Costa - Sierra Tramontana»: un favorito dentro y otro dentro/cerca según el
    punto de prueba.
  - «Costa - Norte y nordeste de Mallorca»: un favorito dentro y otro a 2,4 km.

El script temporal se eliminó al terminar; no forma parte del change.

## Comprobaciones de integración

- `node --check server/proxy.mjs`: correcto.
- Petición local a `/aemet-avisos/rss/CAP_AFAE_ATOM.xml` a través del proxy:
  `200` y 23.403 bytes.
- `docker compose config` con un `.env` temporal: correcto.
- `flutter build web --release --dart-define=AEMET_AVISOS_BASE=/aemet-avisos`:
  correcto.
- `npm run verify`: formato, análisis y 163 tests en verde.
- `scripts/check_changes.sh` y `scripts/check_openspec_config.sh`: correctos.
