import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/aviso.dart';

class ResumenAvisosInicio extends StatelessWidget {
  const ResumenAvisosInicio({
    super.key,
    required this.total,
    required this.nivel,
    required this.favoritos,
    required this.esProximo,
    required this.alAbrir,
  });

  final int total;
  final NivelAviso nivel;
  final int favoritos;
  final bool esProximo;
  final VoidCallback alAbrir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = context.coloresMeteo.colorAviso(nivel);
    final titulo = esProximo
        ? 'Próximo aviso de AEMET'
        : total == 1
        ? '1 aviso activo'
        : '$total avisos activos';
    final detalle = esProximo
        ? 'Nivel ${nivel.etiqueta.toLowerCase()} para tus favoritos'
        : 'Nivel ${nivel.etiqueta.toLowerCase()} · '
              '$favoritos ${favoritos == 1 ? 'favorito' : 'favoritos'}';

    return Card(
      color: color.withValues(alpha: 0.1),
      child: InkWell(
        onTap: alAbrir,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.warning_amber_rounded, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detalle,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Ver',
                style: tema.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
