import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/favorito.dart';
import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/widgets/escena_cielo.dart';
import '../../../../core/widgets/pildora_dato.dart';
import '../../../../core/widgets/pildora_viento.dart';

class TarjetaMunicipioInicio extends StatelessWidget {
  const TarjetaMunicipioInicio({
    super.key,
    required this.favorito,
    required this.resumen,
    required this.error,
    required this.cargando,
    required this.alAbrir,
    required this.alQuitar,
    this.esPrincipal = false,
    this.mostrarChincheta = false,
    this.alElegirPrincipal,
  });

  final Favorito favorito;
  final PrevisionMunicipio? resumen;
  final String? error;
  final bool cargando;
  final VoidCallback alAbrir;
  final VoidCallback alQuitar;
  final bool esPrincipal;
  final bool mostrarChincheta;
  final VoidCallback? alElegirPrincipal;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final dia = resumen?.dias.isNotEmpty == true ? resumen!.dias.first : null;
    final viento = dia?.vientoPrincipal;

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
                          '${favorito.provincia} · ${favorito.comunidad}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (mostrarChincheta)
                    IconButton(
                      tooltip: esPrincipal
                          ? 'Se muestra en Ahora'
                          : 'Mostrar en Ahora',
                      visualDensity: VisualDensity.compact,
                      onPressed: alElegirPrincipal,
                      icon: Icon(
                        esPrincipal ? Icons.push_pin : Icons.push_pin_outlined,
                      ),
                      color: esPrincipal
                          ? tema.colorScheme.primary
                          : tema.colorScheme.onSurfaceVariant,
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
              if (dia != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    EscenaCielo(
                      codigo: dia.codigoCielo,
                      descripcion: dia.descripcionCielo,
                      tamano: 56,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatearTemperatura(dia.tempMax),
                                style: tema.textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1,
                                  color: colores.tempMax,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 6,
                                  bottom: 5,
                                ),
                                child: Text(
                                  formatearTemperatura(dia.tempMin),
                                  style: tema.textTheme.titleMedium?.copyWith(
                                    color: colores.tempMin,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            dia.descripcionCielo.isEmpty
                                ? 'Sin descripción del cielo'
                                : dia.descripcionCielo,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (dia.probabilidadPrecipitacion != null)
                      PildoraDato(
                        icono: Icons.water_drop_outlined,
                        colorIcono: colores.precipitacion,
                        texto: formatearProbabilidad(
                          dia.probabilidadPrecipitacion?.toDouble(),
                        ),
                      ),
                    if (viento != null &&
                        (viento.velocidad != null ||
                            viento.direccion.isNotEmpty))
                      PildoraViento(
                        direccion: viento.direccion,
                        velocidad: viento.velocidad,
                      ),
                  ],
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
                  'Sin previsión disponible',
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
