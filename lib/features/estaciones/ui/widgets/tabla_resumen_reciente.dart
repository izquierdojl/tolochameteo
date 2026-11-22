import 'package:material_ui/material_ui.dart';

import '../../../../core/models/resumen_diario.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/orden.dart';

class TablaResumenReciente extends StatelessWidget {
  const TablaResumenReciente({super.key, required this.dias, this.elaborado});

  final List<ResumenDiarioDia> dias;
  final DateTime? elaborado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (dias.isEmpty) return const SizedBox.shrink();
    final ordenados = masRecientePrimero(dias, (dia) => dia.fecha);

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
                  Icon(Icons.update, size: 18, color: tema.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Días recientes',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    key: const ValueKey('tabla-resumen-provisional'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: tema.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Provisional',
                      style: tema.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tema.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                formatearRangoDias(ordenados.last.fecha, ordenados.first.fecha),
                key: const ValueKey('tabla-resumen-periodo'),
                style: tema.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: tema.colorScheme.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                elaborado == null
                    ? 'Resumen provisional de AEMET.'
                    : formatearActualizado(elaborado),
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Container(
                key: const ValueKey('tabla-resumen-aviso-contenedor'),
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
                        'Datos de AEMET con control de calidad en tiempo real; '
                        'pueden variar respecto a la climatología validada.',
                        key: const ValueKey('tabla-resumen-aviso'),
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                  DataColumn(label: Text('Viento máx.')),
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
                        DataCell(Text(formatearVelocidadMs(dia.vientoMaximo))),
                        DataCell(Text(formatearVelocidadMs(dia.rachaMax))),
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
