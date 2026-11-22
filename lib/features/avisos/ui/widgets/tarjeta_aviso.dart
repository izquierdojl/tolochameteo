import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/aviso.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/iconos_aviso.dart';
import '../aviso_presentacion.dart';

class ChipNivelAviso extends StatelessWidget {
  const ChipNivelAviso({super.key, required this.nivel});

  final NivelAviso nivel;

  @override
  Widget build(BuildContext context) {
    final color = context.coloresMeteo.colorAviso(nivel);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Text(
        nivel.etiqueta,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class TarjetaAviso extends StatelessWidget {
  const TarjetaAviso({super.key, required this.aviso, required this.alAbrir});

  final AvisoAfectado aviso;
  final VoidCallback alAbrir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = context.coloresMeteo.colorAviso(aviso.aviso.nivel);
    final resumen = resumenFavoritosAfectados(aviso);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alAbrir,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            iconoAviso(aviso.aviso.fenomeno),
                            size: 22,
                            color: color,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              aviso.aviso.fenomeno,
                              style: tema.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          ChipNivelAviso(nivel: aviso.aviso.nivel),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        aviso.aviso.zonaNombre,
                        style: tema.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 16,
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              formatearRangoAviso(
                                aviso.aviso.inicio,
                                aviso.aviso.fin,
                              ),
                              style: tema.textTheme.bodySmall?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (aviso.aviso.probabilidad.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.percent,
                              size: 16,
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Probabilidad ${aviso.aviso.probabilidad}',
                              style: tema.textTheme.bodySmall?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (resumen.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          resumen,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  Icons.chevron_right,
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
