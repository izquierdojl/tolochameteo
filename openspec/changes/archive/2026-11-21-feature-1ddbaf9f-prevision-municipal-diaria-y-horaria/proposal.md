# Proposal

## Why

La previsión es el núcleo de TolochaMeteo. El usuario quiere ver de un vistazo los
próximos siete días y las próximas 48 horas de su municipio, con todos los datos que
publica AEMET, sin registro y con una experiencia rápida. Además, la app debe ser útil
desde el primer arranque, aunque todavía no haya configurado la clave de AEMET.

## What Changes

- Cliente AEMET OpenData de dos pasos (`datos` → JSON) con manejo de 401/404/429/red y
  decodificación UTF-8/latin1.
- Parser de previsión diaria JSON y horaria JSON (temperatura, sensación, viento,
  rachas, precipitación, probabilidad, nieve, cota, humedad, cielo y UV).
- Parser del XML público de AEMET como alternativa sin clave.
- Repositorio con caché de 10 minutos y selección de fuente: OpenData si hay clave, XML
  público si no o si OpenData falla.
- Pantalla de previsión con cabecera del municipio, resumen de hoy, pestañas «7 días» y
  «48 horas», tarjetas diarias con detalle por periodos, gráfico de temperatura y
  precipitación y tabla horaria completa.
- Estados de carga, error, sin datos y reintento; fuente mostrada en la UI.

## Capabilities

### New Capabilities

- `prevision-municipal`: previsión diaria y horaria por municipio con fuente AEMET
  OpenData/XML, caché y visualización completa.

### Modified Capabilities

_(ninguna)_

## Impact

- `lib/core/api` (cliente, parsers), `lib/core/repositorios/prevision_repositorio.dart`,
  `lib/core/models/prevision.dart`, `lib/features/prevision`.
- `http`, `xml`, `fl_chart` e `intl`.
- Tests con fixtures reales de AEMET (JSON y XML).
- Sin permisos nuevos; red para datos y atribución a AEMET.

## Fuera de alcance

- Predicción de playas, montaña, marina o UV específica.
- Avisos CAP y notificaciones.
- Previsión por geolocalización inversa: se elige municipio.
