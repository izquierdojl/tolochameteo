import 'package:material_ui/material_ui.dart';

import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/iconos_meteo.dart';

class TablaHoras extends StatelessWidget {
  const TablaHoras({super.key, required this.horas});

  final List<HoraPrevision> horas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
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
                    Icons.table_chart_outlined,
                    size: 18,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Detalle por horas',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Hora local. La precipitación y la nieve se acumulan en la '
                'hora siguiente.',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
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
                  DataColumn(label: Text('Hora')),
                  DataColumn(label: Text('Cielo')),
                  DataColumn(label: Text('Temp.')),
                  DataColumn(label: Text('Sens.')),
                  DataColumn(label: Text('Hum.')),
                  DataColumn(label: Text('Prec.')),
                  DataColumn(label: Text('P. prec.')),
                  DataColumn(label: Text('Nieve')),
                  DataColumn(label: Text('P. nieve')),
                  DataColumn(label: Text('Viento')),
                  DataColumn(label: Text('Racha')),
                ],
                rows: [
                  for (final hora in horas)
                    DataRow(
                      cells: [
                        DataCell(Text(formatearHoraCorta(hora.hora))),
                        DataCell(
                          Tooltip(
                            message: hora.descripcionCielo.isEmpty
                                ? 'Sin descripción'
                                : hora.descripcionCielo,
                            child: Icon(
                              iconoDesdeEstado(
                                hora.codigoCielo,
                                hora.descripcionCielo,
                              ),
                              size: 18,
                              color: tema.colorScheme.primary,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            formatearTemperatura(hora.temperatura),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: tema.colorScheme.tertiary,
                            ),
                          ),
                        ),
                        DataCell(Text(formatearTemperatura(hora.sensacion))),
                        DataCell(Text(formatearHumedad(hora.humedad))),
                        DataCell(
                          Text(formatearPrecipitacion(hora.precipitacion)),
                        ),
                        DataCell(
                          Text(formatearProbabilidad(hora.probPrecipitacion)),
                        ),
                        DataCell(Text(formatearPrecipitacion(hora.nieve))),
                        DataCell(Text(formatearProbabilidad(hora.probNieve))),
                        DataCell(
                          Text(
                            formatearViento(
                              hora.vientoVelocidad,
                              direccion: hora.vientoDireccion,
                            ),
                          ),
                        ),
                        DataCell(Text(formatearRacha(hora.racha))),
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
