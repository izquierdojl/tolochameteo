# Proposal

## Why

La previsión diaria actual pinta el tiempo de hoy dos veces —en la cabecera del
municipio y en la primera tarjeta— y cada tarjeta muestra todos los datos a la vez,
con duplicidades entre el resumen, los periodos y «Más datos». En móvil, los siete
días ocupan varias pantallas y cuesta comparar la semana de un vistazo.

## What Changes

- La tarjeta de identidad del municipio desaparece: el municipio se identifica en
  el selector de favoritos y la fuente y la actualización pasan a un pie al final
  de la previsión.
- Las siete tarjetas diarias pasan a ser homogéneas y compactas: día y fecha,
  escena del cielo, máxima/mínima, probabilidad de precipitación, flecha de
  dirección y velocidad del viento y una barra de rango térmico semanal, con el
  bloque de datos alineado a la derecha. Hoy va primera y resaltada.
- El detalle del día —descripción del cielo, periodos, muestras cada 6 h,
  viento por periodos, racha, sensación, humedad, UV y cota— queda plegado por
  defecto y se expande con un solo toque, sin expansores anidados.
- Se eliminan duplicidades: humedad, UV, sensación y cota aparecen solo en el
  detalle; el viento del día se muestra en el resumen y el de cada periodo en el
  detalle.
- La fuente y la actualización de la pestaña activa se muestran en el pie al
  cambiar entre «7 días» y «48 horas».
- Sin cambios en datos, parsers, caché ni en la pestaña horaria.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `prevision-municipal`: el resumen diario pasa a ser compacto, con el viento del
  día, y el detalle (periodos y muestras de 6 h incluidas) expandible y plegado por
  defecto; la identidad del municipio no se repite y la fuente/actualización vive
  en un pie.

## Impact

- UI: `lib/features/prevision/ui/prevision_pantalla.dart`,
  `lib/features/prevision/ui/widgets/tarjeta_dia.dart`,
  `lib/features/prevision/ui/widgets/pie_prevision.dart` y widgets de apoyo para el
  resumen compacto, la barra de rango y el detalle del día. Se elimina
  `lib/features/prevision/ui/widgets/cabecera_prevision.dart`.
- Tests: `test/tarjeta_dia_test.dart`, `test/pie_prevision_test.dart`,
  `test/prevision_pantalla_test.dart` y `test/rango_termico_test.dart`. Además se
  actualiza el fixture CAP de avisos a 2035 porque estaba caducado; no cambia el
  comportamiento de avisos.
- Docs: capturas `docs/capturas/prevision-7-dias.png` y
  `docs/capturas/prevision-periodos.png`.
- Sin cambios en `lib/core` (modelos, parsers, repositorios), red, persistencia ni
  dependencias.
- Todas las plataformas (Android, iOS, Linux, Windows y web) usan el mismo widget;
  no hay comportamiento específico por plataforma.
- La app conserva estados explícitos de carga, error y vacío sin conexión, y la
  previsión sigue funcionando sin clave mediante el XML público; solo la obtención
  de datos requiere red.

## Fuera de alcance

- Cambiar la pestaña «48 horas», el gráfico o la tabla horaria.
- Cambiar el modelo de datos, los parsers, la caché o las fuentes de AEMET.
- Añadir persistencia del estado plegado/expandido entre sesiones.
- Reorganizar la cabecera de la pantalla, el selector de favoritos o el ancho
  máximo en escritorio.
- Cambiar Inicio, Estaciones, Avisos o Mapas.
