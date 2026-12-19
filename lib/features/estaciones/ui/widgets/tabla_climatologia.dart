import 'package:material_ui/material_ui.dart';

import '../../../../core/models/observacion.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/orden.dart';
import '../../../../core/widgets/tabla_compacta.dart';

class TablaClimatologia extends StatelessWidget {
  const TablaClimatologia({super.key, required this.dias, this.hoy});

  final List<ObservacionDiaria> dias;
  final DateTime? hoy;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (dias.isEmpty) return const SizedBox.shrink();
    final ordenados = masRecientePrimero(dias, (dia) => dia.fecha);

    final referencia = hoy ?? DateTime.now();
    final ayer = DateTime(
      referencia.year,
      referencia.month,
      referencia.day - 1,
    );
    final ultima = ordenados.first.fecha;
    final sinValidar = ultima.isBefore(
      DateTime(ayer.year, ayer.month, ayer.day),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_view_week_outlined,
                    size: 18,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Climatología validada',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  Text(
                    formatearRangoDias(
                      ordenados.last.fecha,
                      ordenados.first.fecha,
                    ),
                    key: const ValueKey('tabla-climatologia-periodo'),
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: tema.colorScheme.primary,
                    ),
                  ),
                  Text(
                    'Valores climatológicos diarios validados por AEMET.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (sinValidar) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  key: const ValueKey('tabla-climatologia-aviso-contenedor'),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tema.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'AEMET publica la climatología validada con unos '
                          '4 días de retraso. Los datos posteriores al '
                          '${formatearDiaMes(ultima)} aún no están validados.',
                          key: const ValueKey('tabla-climatologia-aviso'),
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            TablaCompacta(
              columnas: const [
                'Día',
                'Media',
                'Mín.',
                'Máx.',
                'Prec.',
                'Viento medio',
                'Racha',
              ],
              columnasResumen: const [
                ColumnaCompacta('Día', flex: 4),
                ColumnaCompacta('Mín.', flex: 2),
                ColumnaCompacta('Máx.', flex: 2),
                ColumnaCompacta('Prec.', flex: 3),
              ],
              filas: [for (final dia in ordenados) _fila(tema, dia)],
            ),
          ],
        ),
      ),
    );
  }

  FilaTablaCompacta _fila(ThemeData tema, ObservacionDiaria dia) {
    final fecha = formatearFechaCorta(dia.fecha);
    final media = formatearTemperaturaDecimal(dia.temperaturaMedia);
    final minima = formatearTemperaturaDecimal(dia.temperaturaMin);
    final maxima = Text(
      formatearTemperaturaDecimal(dia.temperaturaMax),
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: tema.colorScheme.tertiary,
      ),
    );
    final precipitacion = formatearPrecipitacion(dia.precipitacion);
    final viento = dia.vientoMedio == null
        ? '—'
        : '${dia.vientoMedio!.toStringAsFixed(1)} m/s';
    final racha = dia.rachaMax == null
        ? '—'
        : '${dia.rachaMax!.toStringAsFixed(1)} m/s';
    return FilaTablaCompacta(
      clave: 'clim-${dia.fecha.toIso8601String()}',
      celdas: [
        Text(fecha),
        Text(media),
        Text(minima),
        maxima,
        Text(precipitacion),
        Text(viento),
        Text(racha),
      ],
      resumen: [Text(fecha), Text(minima), maxima, Text(precipitacion)],
      detalle: [
        DatoDetalle('Media', media),
        DatoDetalle('Viento medio', viento),
        DatoDetalle('Racha', racha),
      ],
    );
  }
}
