import 'package:material_ui/material_ui.dart';

import '../../../../core/models/observacion.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/orden.dart';

class TablaObservacionesEstacion extends StatelessWidget {
  const TablaObservacionesEstacion({super.key, required this.observaciones});

  final List<Observacion> observaciones;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (observaciones.isEmpty) return const SizedBox.shrink();
    final ordenadas = masRecientePrimero(observaciones, (o) => o.fecha);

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
                  Text(
                    'Últimas horas',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Más reciente arriba',
                    style: tema.textTheme.labelSmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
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
                  DataColumn(label: Text('Hora')),
                  DataColumn(label: Text('Temp.')),
                  DataColumn(label: Text('Sens.')),
                  DataColumn(label: Text('Hum.')),
                  DataColumn(label: Text('Prec.')),
                  DataColumn(label: Text('Viento')),
                  DataColumn(label: Text('Racha')),
                ],
                rows: [
                  for (final observacion in ordenadas)
                    DataRow(
                      cells: [
                        DataCell(Text(formatearHoraDato(observacion.fecha))),
                        DataCell(
                          Text(
                            formatearTemperatura(observacion.temperatura),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: tema.colorScheme.tertiary,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(formatearTemperatura(observacion.sensacion)),
                        ),
                        DataCell(Text(formatearHumedad(observacion.humedad))),
                        DataCell(
                          Text(
                            formatearPrecipitacion(observacion.precipitacion),
                          ),
                        ),
                        DataCell(
                          Text(
                            formatearViento(
                              observacion.vientoVelocidad,
                              direccion: formatearDireccionGrados(
                                observacion.vientoDireccion,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(formatearRacha(observacion.rachaMax))),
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
