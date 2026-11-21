# Design

## API

- `AemetCliente` encapsula el patrón de dos pasos: el primer GET devuelve un sobre con
  `estado` y `datos`; el segundo descarga el JSON real. Usa `api_key` como query, timeout
  de 30 s y errores tipados (`AemetError`).
- La decodificación prueba UTF-8 estricto y cae a latin1; limpia BOM. AEMET mezcla
  codificaciones según el recurso.
- `AemetXmlCliente` descarga `localidad_{id}.xml` y `localidad_h_{id}.xml` sin clave.

## Modelo y parsers

- `DiaPrevision` conserva los periodos (`00-24`, `00-06`, etc.) para poder mostrar el
  detalle, además de máximas/mínimas, UV, humedad y sensación.
- `HoraPrevision` normaliza las listas horarias de JSON y XML; las probabilidades por
  bloques (`0107`, `0713`…) se asignan a cada hora.
- Los parsers ignoran campos ausentes o vacíos y aceptan valores numéricos como cadena.

## Repositorio y caché

- `PrevisionRepositorio` cachea por municipio y fuente 10 minutos.
- Si hay clave, intenta OpenData; ante cualquier `AemetError` cae al XML público, que no
  necesita clave. La fuente final se muestra en la UI.
- Se puede limpiar la caché al pulsar recargar.

## UI

- SegmentedButton 7 días / 48 horas.
- Tarjetas diarias con icono, máx/mín, probabilidad, viento, racha, sensación, humedad,
  UV y cota; `ExpansionTile` con todos los periodos.
- Gráfico `fl_chart` de temperatura y barras de precipitación, con scroll horizontal
  para 48 h; tabla `DataTable` con todas las columnas.
- Estados: carga, error con reintento, sin datos, sin municipio seleccionado.

## Verificación

- Tests de parsers JSON y XML con fixtures de Getafe y Madrid.
- `flutter analyze`, `flutter test`, APK/Linux/web.
