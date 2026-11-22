import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/favorito.dart';
import '../../../../core/models/observacion.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/widgets/pildora_dato.dart';
import '../../../../core/widgets/pildora_viento.dart';

class TarjetaEstacionInicio extends StatelessWidget {
  const TarjetaEstacionInicio({
    super.key,
    required this.favorito,
    required this.resumen,
    required this.error,
    required this.cargando,
    required this.sinClave,
    required this.alAbrir,
    required this.alQuitar,
  });

  final Favorito favorito;
  final Observacion? resumen;
  final String? error;
  final bool cargando;
  final bool sinClave;
  final VoidCallback alAbrir;
  final VoidCallback alQuitar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final observacion = resumen;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alAbrir,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          favorito.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${favorito.provincia} · ${favorito.altitud ?? 0} m',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Quitar de favoritos',
                    visualDensity: VisualDensity.compact,
                    onPressed: alQuitar,
                    icon: const Icon(Icons.star),
                    color: tema.colorScheme.primary,
                  ),
                ],
              ),
              if (observacion != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: tema.colorScheme.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.thermostat,
                        size: 32,
                        color: colores.tempMax,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formatearTemperatura(observacion.temperatura),
                      style: tema.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1,
                        color: colores.tempMax,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Sens. ${formatearTemperatura(observacion.sensacion)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    PildoraDato(
                      icono: Icons.opacity,
                      texto: 'Hum. ${formatearHumedad(observacion.humedad)}',
                    ),
                    if (observacion.vientoVelocidad != null ||
                        observacion.vientoDireccion != null)
                      PildoraViento(
                        grados: observacion.vientoDireccion,
                        velocidad: observacion.vientoVelocidad,
                      ),
                    if (observacion.rachaMax != null)
                      PildoraDato(
                        icono: Icons.speed,
                        texto: 'Racha ${formatearRacha(observacion.rachaMax)}',
                      ),
                    if ((observacion.precipitacion ?? 0) > 0)
                      PildoraDato(
                        icono: Icons.water_drop_outlined,
                        colorIcono: colores.precipitacion,
                        texto: formatearPrecipitacion(
                          observacion.precipitacion,
                        ),
                      ),
                    if ((observacion.nieve ?? 0) > 0)
                      PildoraDato(
                        icono: Icons.ac_unit,
                        colorIcono: colores.tempMin,
                        texto: formatearPrecipitacion(observacion.nieve),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  formatearHoraDato(observacion.fecha),
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ] else if (sinClave) ...[
                const SizedBox(height: 8),
                Text(
                  'Añade una clave de AEMET para ver sus datos.',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ] else if (error != null) ...[
                const SizedBox(height: 8),
                Text(
                  error!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.error,
                  ),
                ),
              ] else if (cargando) ...[
                const SizedBox(height: 10),
                const LinearProgressIndicator(minHeight: 2),
              ] else ...[
                const SizedBox(height: 8),
                Text(
                  'Sin datos recientes',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
