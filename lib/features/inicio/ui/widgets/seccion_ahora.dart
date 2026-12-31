import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/favorito.dart';
import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/widgets/escena_cielo.dart';
import '../../../../core/widgets/pildora_dato.dart';
import '../../../../core/widgets/pildora_viento.dart';

class SeccionAhora extends StatelessWidget {
  const SeccionAhora({
    super.key,
    required this.favorito,
    required this.hora,
    required this.cargando,
    required this.error,
    required this.alAbrir,
  });

  final Favorito favorito;
  final HoraPrevision? hora;
  final bool cargando;
  final String? error;
  final VoidCallback alAbrir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final datos = hora;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alAbrir,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 20,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ahora',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      favorito.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (datos != null)
                _DatosAhora(hora: datos)
              else if (cargando) ...[
                Text(
                  'Cargando previsión de ${favorito.nombre}…',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                const LinearProgressIndicator(minHeight: 2),
              ] else if (error != null)
                Text(
                  error!,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.error,
                  ),
                )
              else
                Text(
                  'No hay previsión para esta hora',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatosAhora extends StatelessWidget {
  const _DatosAhora({required this.hora});

  final HoraPrevision hora;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final mostrarCielo =
        hora.codigoCielo.isNotEmpty || hora.descripcionCielo.isNotEmpty;
    final precipitacion = _textoPrecipitacion(hora);
    final mostrarTemperatura = hora.temperatura != null;
    final mostrarFila =
        mostrarCielo || mostrarTemperatura || hora.descripcionCielo.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mostrarFila) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (mostrarCielo) ...[
                EscenaCielo(
                  codigo: hora.codigoCielo,
                  descripcion: hora.descripcionCielo,
                  tamano: 56,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (mostrarTemperatura)
                      Text(
                        formatearTemperatura(hora.temperatura),
                        style: tema.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1,
                          color: colores.tempMax,
                        ),
                      ),
                    if (hora.descripcionCielo.isNotEmpty) ...[
                      if (mostrarTemperatura) const SizedBox(height: 4),
                      Text(
                        hora.descripcionCielo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        Text(
          'Previsión de las ${formatearHoraCorta(hora.hora)}',
          style: tema.textTheme.labelSmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            if (hora.sensacion != null)
              PildoraDato(
                icono: Icons.thermostat,
                texto: 'Sens. ${formatearTemperatura(hora.sensacion)}',
              ),
            if (precipitacion != null)
              PildoraDato(
                icono: Icons.water_drop_outlined,
                colorIcono: colores.precipitacion,
                texto: precipitacion,
              ),
            if (hora.vientoVelocidad != null || hora.vientoDireccion.isNotEmpty)
              PildoraViento(
                direccion: hora.vientoDireccion,
                velocidad: hora.vientoVelocidad,
              ),
            if (hora.racha != null)
              PildoraDato(
                icono: Icons.speed,
                texto: 'Racha ${formatearRacha(hora.racha)}',
              ),
            if (hora.humedad != null)
              PildoraDato(
                icono: Icons.opacity,
                texto: 'Hum. ${formatearHumedad(hora.humedad)}',
              ),
          ],
        ),
      ],
    );
  }
}

String? _textoPrecipitacion(HoraPrevision hora) {
  final partes = <String>[];
  if (hora.probPrecipitacion != null) {
    partes.add(formatearProbabilidad(hora.probPrecipitacion));
  }
  if (hora.precipitacion != null && hora.precipitacion! > 0) {
    partes.add(formatearPrecipitacion(hora.precipitacion));
  }
  return partes.isEmpty ? null : partes.join(' · ');
}
