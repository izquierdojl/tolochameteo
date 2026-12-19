import 'package:material_ui/material_ui.dart';

import '../../../../core/models/observacion.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/orden.dart';
import '../../../../core/widgets/tabla_compacta.dart';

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
                  Flexible(
                    child: Text(
                      'Últimas horas',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Más reciente arriba',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TablaCompacta(
              columnas: const [
                'Hora',
                'Temp.',
                'Sens.',
                'Hum.',
                'Prec.',
                'Viento',
                'Racha',
              ],
              columnasResumen: const [
                ColumnaCompacta('Hora', flex: 3),
                ColumnaCompacta('Temp.', flex: 2),
                ColumnaCompacta('Prec.', flex: 2),
                ColumnaCompacta('Viento', flex: 4),
              ],
              filas: [
                for (final observacion in ordenadas) _fila(tema, observacion),
              ],
            ),
          ],
        ),
      ),
    );
  }

  FilaTablaCompacta _fila(ThemeData tema, Observacion observacion) {
    final hora = formatearHoraDato(observacion.fecha);
    final temperatura = Text(
      formatearTemperatura(observacion.temperatura),
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: tema.colorScheme.tertiary,
      ),
    );
    final precipitacion = formatearPrecipitacion(observacion.precipitacion);
    final viento = formatearViento(
      observacion.vientoVelocidad,
      direccion: formatearDireccionGrados(observacion.vientoDireccion),
    );
    final racha = formatearRacha(observacion.rachaMax);
    return FilaTablaCompacta(
      clave: 'obs-${observacion.fecha.toIso8601String()}',
      celdas: [
        Text(hora),
        temperatura,
        Text(formatearTemperatura(observacion.sensacion)),
        Text(formatearHumedad(observacion.humedad)),
        Text(precipitacion),
        Text(viento),
        Text(racha),
      ],
      resumen: [
        Text(hora),
        temperatura,
        Text(precipitacion),
        Text(observacion.rachaMax == null ? viento : '$viento\nracha $racha'),
      ],
      detalle: [
        DatoDetalle('Sensación', formatearTemperatura(observacion.sensacion)),
        DatoDetalle('Humedad', formatearHumedad(observacion.humedad)),
      ],
    );
  }
}
