import 'package:material_ui/material_ui.dart';

import '../../../../core/models/resumen_diario.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/orden.dart';
import '../../../../core/widgets/tabla_compacta.dart';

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
                  Flexible(
                    child: Text(
                      'Días recientes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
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
              child: Wrap(
                spacing: 8,
                children: [
                  Text(
                    formatearRangoDias(
                      ordenados.last.fecha,
                      ordenados.first.fecha,
                    ),
                    key: const ValueKey('tabla-resumen-periodo'),
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: tema.colorScheme.primary,
                    ),
                  ),
                  Text(
                    elaborado == null
                        ? 'Resumen provisional de AEMET.'
                        : formatearActualizado(elaborado),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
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
            TablaCompacta(
              columnas: const [
                'Día',
                'Media',
                'Mín.',
                'Máx.',
                'Prec.',
                'Viento máx.',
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

  FilaTablaCompacta _fila(ThemeData tema, ResumenDiarioDia dia) {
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
    final viento = formatearVelocidadMs(dia.vientoMaximo);
    final racha = formatearVelocidadMs(dia.rachaMax);
    return FilaTablaCompacta(
      clave: 'resumen-${dia.fecha.toIso8601String()}',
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
        DatoDetalle('Viento máx.', viento),
        DatoDetalle('Racha', racha),
      ],
    );
  }
}
