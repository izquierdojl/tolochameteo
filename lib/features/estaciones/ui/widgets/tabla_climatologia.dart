import 'package:material_ui/material_ui.dart';

import '../../../../core/models/observacion.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/orden.dart';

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
                  Text(
                    'Climatología validada',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                formatearRangoDias(ordenados.last.fecha, ordenados.first.fecha),
                key: const ValueKey('tabla-climatologia-periodo'),
                style: tema.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: tema.colorScheme.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Valores climatológicos diarios validados por AEMET.',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                horizontalMargin: 8,
                headingRowHeight: 36,
                dataRowMinHeight: 34,
                dataRowMaxHeight: 40,
                headingTextStyle: tema.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                dataTextStyle: tema.textTheme.bodySmall,
                columns: const [
                  DataColumn(label: Text('Día')),
                  DataColumn(label: Text('Media')),
                  DataColumn(label: Text('Mín.')),
                  DataColumn(label: Text('Máx.')),
                  DataColumn(label: Text('Prec.')),
                  DataColumn(label: Text('Viento medio')),
                  DataColumn(label: Text('Racha')),
                ],
                rows: [
                  for (final dia in ordenados)
                    DataRow(
                      cells: [
                        DataCell(Text(formatearFechaCorta(dia.fecha))),
                        DataCell(
                          Text(
                            formatearTemperaturaDecimal(dia.temperaturaMedia),
                          ),
                        ),
                        DataCell(
                          Text(formatearTemperaturaDecimal(dia.temperaturaMin)),
                        ),
                        DataCell(
                          Text(
                            formatearTemperaturaDecimal(dia.temperaturaMax),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: tema.colorScheme.tertiary,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(formatearPrecipitacion(dia.precipitacion)),
                        ),
                        DataCell(
                          Text(
                            dia.vientoMedio == null
                                ? '—'
                                : '${dia.vientoMedio!.toStringAsFixed(1)} m/s',
                          ),
                        ),
                        DataCell(
                          Text(
                            dia.rachaMax == null
                                ? '—'
                                : '${dia.rachaMax!.toStringAsFixed(1)} m/s',
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
