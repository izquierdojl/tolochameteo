import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/aviso.dart';
import '../../../core/utilidades/formato.dart';
import '../../../core/widgets/estados.dart';
import 'aviso_detalle_pantalla.dart';
import 'avisos_controller.dart';
import 'widgets/tarjeta_aviso.dart';

class AvisosPantalla extends StatefulWidget {
  const AvisosPantalla({super.key, required this.alExplorar});

  final VoidCallback alExplorar;

  @override
  State<AvisosPantalla> createState() => _AvisosPantallaState();
}

class _AvisosPantallaState extends State<AvisosPantalla> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controlador = context.read<AvisosController>();
      if (!controlador.cargado && !controlador.cargando) {
        controlador.cargar();
      }
    });
  }

  Future<void> _abrirAemet() async {
    final uri = Uri.parse('https://www.aemet.es/es/eltiempo/prediccion/avisos');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la página de AEMET.')),
      );
    }
  }

  void _abrirDetalle(AvisoAfectado aviso) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AvisoDetallePantalla(aviso: aviso),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<AvisosController>();
    final tema = Theme.of(context);

    return RefreshIndicator(
      onRefresh: controlador.recargar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Avisos',
                      style: tema.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Avisos oficiales de AEMET para tus favoritos.',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Recargar avisos',
                onPressed: controlador.cargando ? null : controlador.recargar,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const ChipFuente(
                texto: 'AEMET · CAP',
                icono: Icons.warning_amber,
              ),
              if (controlador.actualizado != null)
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.schedule, size: 16),
                  label: Text(
                    formatearActualizado(controlador.actualizado),
                    style: tema.textTheme.labelSmall,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (controlador.sinFavoritos)
            EstadoVacio(
              icono: Icons.star_border,
              titulo: 'Aún no hay favoritos',
              mensaje:
                  'Guarda un municipio o una estación para ver qué avisos de '
                  'AEMET les afectan.',
              accionTexto: 'Explorar',
              alAccion: widget.alExplorar,
            )
          else if (controlador.cargando && controlador.resultado == null)
            const EstadoCargando(mensaje: 'Consultando avisos de AEMET…')
          else if (controlador.error != null && controlador.resultado == null)
            EstadoError(
              mensaje: controlador.error!,
              alReintentar: controlador.recargar,
            )
          else ...[
            if (controlador.error != null) ...[
              Card(
                color: tema.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: tema.colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${controlador.error} Se muestran los últimos datos '
                          'disponibles.',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (controlador.avisos.isEmpty)
              EstadoVacio(
                icono: Icons.verified_outlined,
                titulo: 'Sin avisos para tus favoritos',
                mensaje: controlador.totalAvisosEspana > 0
                    ? 'AEMET tiene ${controlador.totalAvisosEspana} avisos '
                          'activos, pero ninguno afecta a tus favoritos.'
                    : 'AEMET no tiene avisos activos en España en este '
                          'momento.',
                accionTexto: 'Ver mapa oficial',
                alAccion: _abrirAemet,
              )
            else ...[
              if (controlador.activos.isNotEmpty) ...[
                _TituloSeccion(
                  titulo: 'Ahora',
                  icono: Icons.warning_amber_rounded,
                  total: controlador.activos.length,
                ),
                const SizedBox(height: 8),
                for (final aviso in controlador.activos) ...[
                  TarjetaAviso(
                    aviso: aviso,
                    alAbrir: () => _abrirDetalle(aviso),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
              if (controlador.proximos.isNotEmpty) ...[
                const SizedBox(height: 8),
                _TituloSeccion(
                  titulo: 'Próximas 48 h',
                  icono: Icons.schedule,
                  total: controlador.proximos.length,
                ),
                const SizedBox(height: 8),
                for (final aviso in controlador.proximos) ...[
                  TarjetaAviso(
                    aviso: aviso,
                    alAbrir: () => _abrirDetalle(aviso),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          ],
          const SizedBox(height: 12),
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

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion({
    required this.titulo,
    required this.icono,
    required this.total,
  });

  final String titulo;
  final IconData icono;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      children: [
        Icon(icono, size: 20, color: tema.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          titulo,
          style: tema.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        Chip(
          visualDensity: VisualDensity.compact,
          label: Text('$total', style: tema.textTheme.labelSmall),
        ),
      ],
    );
  }
}
