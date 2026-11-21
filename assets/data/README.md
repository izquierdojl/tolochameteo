# Catálogos locales

`municipios.json` y `estaciones.json` permiten que la búsqueda por nombre, provincia,
comunidad autónoma y cercanía funcione sin depender de la API de AEMET.

## Regenerar

```bash
python3 scripts/generate_catalogs.py
```

El script descarga las fuentes a una caché temporal y reescribe los dos JSON.

## Fuentes

- **Municipios**: [ManuelCebreiro/spanish-cities-info](https://github.com/ManuelCebreiro/spanish-cities-info)
  (ISC), a partir de la relación de municipios del INE (2026) y de los centroides
  municipales de `georef-spain-municipio` (Opendatasoft, CC BY 4.0, datos IGN).
- **Estaciones**: inventario de estaciones de AEMET OpenData, instantánea del
  2026-02-18 publicada en [MatheusFeijoo/Aemet_collection](https://github.com/MatheusFeijoo/Aemet_collection).
  Los datos originales son de AEMET y se reutilizan citando a AEMET como autora.

Los catálogos se actualizan con un change `infra` cuando cambien las fuentes.
