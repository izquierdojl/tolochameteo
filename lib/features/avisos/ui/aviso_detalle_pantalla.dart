import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/models/aviso.dart';
import '../../../core/utilidades/formato.dart';
import '../../../core/utilidades/iconos_aviso.dart';
import 'aviso_presentacion.dart';
import 'widgets/tarjeta_aviso.dart';

class AvisoDetallePantalla extends StatelessWidget {
  const AvisoDetallePantalla({super.key, required this.aviso});

  final AvisoAfectado aviso;

  Future<void> _abrirAemet(BuildContext context) async {
    final enlace = aviso.aviso.enlace;
    if (enlace.isEmpty) return;
    final uri = Uri.tryParse(enlace);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la página de AEMET.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = context.coloresMeteo.colorAviso(aviso.aviso.nivel);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del aviso')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            color: color.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        iconoAviso(aviso.aviso.fenomeno),
                        color: color,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          aviso.aviso.fenomeno,
                          style: tema.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      ChipNivelAviso(nivel: aviso.aviso.nivel),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    aviso.aviso.zonaNombre,
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _LineaDato(
                    icono: Icons.schedule,
                    texto: formatearRangoAviso(
                      aviso.aviso.inicio,
                      aviso.aviso.fin,
                    ),
                  ),
                  if (aviso.aviso.probabilidad.isNotEmpty)
                    _LineaDato(
                      icono: Icons.percent,
                      texto: 'Probabilidad ${aviso.aviso.probabilidad}',
                    ),
                  _LineaDato(
                    icono: Icons.gavel_outlined,
                    texto:
                        '${aviso.aviso.nivel.etiqueta}: '
                        '${aviso.aviso.nivel.descripcion}',
                  ),
                ],
              ),
            ),
          ),
          if (aviso.aviso.descripcion.isNotEmpty) ...[
            const SizedBox(height: 16),
            _Seccion(
              titulo: 'Descripción',
              icono: Icons.info_outline,
              texto: aviso.aviso.descripcion,
            ),
          ],
          if (aviso.aviso.instruccion.isNotEmpty) ...[
            const SizedBox(height: 16),
            _Seccion(
              titulo: 'Qué hacer',
              icono: Icons.health_and_safety_outlined,
              texto: aviso.aviso.instruccion,
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Favoritos afectados',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (aviso.favoritos.isEmpty)
                    Text(
                      'Ningún favorito coincide con esta zona.',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    for (final afectado in aviso.favoritos)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              afectado.dentro
                                  ? Icons.check_circle_outline
                                  : Icons.near_me_outlined,
                              size: 18,
                              color: afectado.dentro
                                  ? color
                                  : tema.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                detalleFavoritoAfectado(afectado),
                                style: tema.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 8),
                  Text(
                    'El municipio se representa por su centro y la estación por '
                    'su coordenada. «Cerca» no significa que el aviso cubra '
                    'todo el término municipal.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (aviso.aviso.enlace.isNotEmpty) ...[
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => _abrirAemet(context),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Ver en AEMET'),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Avisos oficiales de AEMET · Plan Meteoalerta. © AEMET. '
            'Esta app no sustituye a los canales oficiales de emergencia.',
            textAlign: TextAlign.center,
            style: tema.textTheme.labelSmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LineaDato extends StatelessWidget {
  const _LineaDato({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(texto, style: tema.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion({
    required this.titulo,
    required this.icono,
    required this.texto,
  });

  final String titulo;
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, size: 20, color: tema.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              texto,
              style: tema.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
