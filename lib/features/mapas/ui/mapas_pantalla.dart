import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/servicios/radar.dart';
import '../../../core/servicios/ubicacion.dart';
import '../../../core/utilidades/formato.dart';
import '../../../core/widgets/estados.dart';

class MapasPantalla extends StatefulWidget {
  const MapasPantalla({super.key});

  @override
  State<MapasPantalla> createState() => _MapasPantallaState();
}

class _MapasPantallaState extends State<MapasPantalla> {
  final MapController _mapa = MapController();
  final ServicioUbicacion _ubicacion = ServicioUbicacion();
  bool _centrando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controlador = context.read<MapasController>();
      if (controlador.marcosRainViewer.isEmpty &&
          controlador.marcosAemet.isEmpty) {
        controlador.inicializar();
      }
    });
  }

  @override
  void dispose() {
    _mapa.dispose();
    super.dispose();
  }

  Future<void> _abrir(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _irAUbicacion() async {
    setState(() => _centrando = true);
    final resultado = await _ubicacion.obtener();
    if (!mounted) return;
    setState(() => _centrando = false);
    if (resultado.posicion != null) {
      _mapa.move(
        LatLng(resultado.posicion!.latitud, resultado.posicion!.longitud),
        8,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resultado.mensaje ?? 'Ubicación no disponible.'),
        ),
      );
    }
  }

  void _abrirMapasAemet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.radar),
              title: const Text('Radar de AEMET'),
              subtitle: const Text('Composición nacional y radares regionales'),
              onTap: () =>
                  _abrir('https://www.aemet.es/es/eltiempo/observacion/radar'),
            ),
            ListTile(
              leading: const Icon(Icons.satellite_alt_outlined),
              title: const Text('Satélite'),
              subtitle: const Text('Imágenes de satélite de AEMET'),
              onTap: () => _abrir(
                'https://www.aemet.es/es/eltiempo/observacion/satelite/infra',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bolt_outlined),
              title: const Text('Rayos'),
              subtitle: const Text('Descargas registradas en España'),
              onTap: () =>
                  _abrir('https://www.aemet.es/es/eltiempo/observacion/rayos'),
            ),
            ListTile(
              leading: const Icon(Icons.map_outlined),
              title: const Text('Mapas del tiempo'),
              subtitle: const Text('Análisis y mapas previstos'),
              onTap: () =>
                  _abrir('https://www.aemet.es/es/eltiempo/prediccion/mapas'),
            ),
            ListTile(
              leading: const Icon(Icons.warning_amber_outlined),
              title: const Text('Avisos meteorológicos'),
              subtitle: const Text('Fenómenos adversos en vigor'),
              onTap: () =>
                  _abrir('https://www.aemet.es/es/eltiempo/prediccion/avisos'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<MapasController>();
    final tema = Theme.of(context);
    final marcoRain = controlador.marcoRainViewer;
    final marcoAemet = controlador.marcoAemet;
    final boundsAemet = controlador.boundsAemet;
    final total = controlador.totalMarcos;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mapas',
                          style: tema.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Radar de lluvia y mapas de AEMET.',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Recargar radar',
                    onPressed: controlador.cargando
                        ? null
                        : controlador.recargar,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                ChoiceChip(
                                  label: const Text('RainViewer'),
                                  avatar: const Icon(Icons.radar, size: 16),
                                  selected:
                                      controlador.fuente ==
                                      FuenteRadar.rainViewer,
                                  onSelected: (_) => controlador.cambiarFuente(
                                    FuenteRadar.rainViewer,
                                  ),
                                ),
                                ChoiceChip(
                                  label: const Text('AEMET'),
                                  avatar: const Icon(
                                    Icons.cloud_outlined,
                                    size: 16,
                                  ),
                                  selected:
                                      controlador.fuente == FuenteRadar.aemet,
                                  onSelected: (_) => controlador.cambiarFuente(
                                    FuenteRadar.aemet,
                                  ),
                                ),
                                ChoiceChip(
                                  label: const Text('Sin radar'),
                                  selected:
                                      controlador.fuente == FuenteRadar.ninguna,
                                  onSelected: (_) => controlador.cambiarFuente(
                                    FuenteRadar.ninguna,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: controlador.visible
                                ? 'Ocultar radar'
                                : 'Mostrar radar',
                            onPressed: controlador.alternarVisible,
                            icon: Icon(
                              controlador.visible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton.filledTonal(
                            tooltip: controlador.reproduciendo
                                ? 'Pausar animación'
                                : 'Reproducir animación',
                            onPressed: total > 1
                                ? controlador.alternarReproduccion
                                : null,
                            icon: Icon(
                              controlador.reproduciendo
                                  ? Icons.pause
                                  : Icons.play_arrow,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: total == 0
                                  ? 0
                                  : controlador.indice
                                        .clamp(0, total - 1)
                                        .toDouble(),
                              max: total <= 1 ? 1 : (total - 1).toDouble(),
                              divisions: total > 1 ? total - 1 : null,
                              onChanged: total > 1 ? controlador.irA : null,
                            ),
                          ),
                          SizedBox(
                            width: 92,
                            child: Text(
                              controlador.fechaMarco == null
                                  ? '—'
                                  : formatearHora(controlador.fechaMarco!),
                              textAlign: TextAlign.end,
                              style: tema.textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              switch (controlador.fuente) {
                                FuenteRadar.rainViewer =>
                                  'Radar global de RainViewer · últimas 2 h',
                                FuenteRadar.aemet =>
                                  'AEMET · composición nacional de radares',
                                FuenteRadar.ninguna =>
                                  'Mapa base sin capa de radar',
                              },
                              style: tema.textTheme.labelSmall?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _abrirMapasAemet,
                            icon: const Icon(Icons.open_in_new, size: 16),
                            label: const Text('Mapas AEMET'),
                          ),
                        ],
                      ),
                      if (controlador.error != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          controlador.error!,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapa,
                options: const MapOptions(
                  initialCenter: LatLng(40.15, -3.6),
                  initialZoom: 5.4,
                  minZoom: 4,
                  maxZoom: 13,
                  interactionOptions: InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.izquierdojl.tolochameteo',
                  ),
                  if (controlador.visible &&
                      controlador.fuente == FuenteRadar.rainViewer &&
                      marcoRain != null)
                    TileLayer(
                      key: ValueKey(marcoRain.path),
                      urlTemplate: marcoRain.plantilla,
                      maxNativeZoom: 7,
                      maxZoom: 13,
                      userAgentPackageName: 'com.izquierdojl.tolochameteo',
                      tileBuilder: (context, tileWidget, tile) =>
                          Opacity(opacity: 0.75, child: tileWidget),
                    ),
                  if (controlador.visible &&
                      controlador.fuente == FuenteRadar.aemet &&
                      marcoAemet != null &&
                      boundsAemet != null)
                    OverlayImageLayer(
                      overlayImages: [
                        OverlayImage(
                          bounds: LatLngBounds(
                            LatLng(boundsAemet.sur, boundsAemet.oeste),
                            LatLng(boundsAemet.norte, boundsAemet.este),
                          ),
                          opacity: 0.82,
                          gaplessPlayback: true,
                          imageProvider: NetworkImage(marcoAemet.url),
                        ),
                      ],
                    ),
                  ExpandableAttributionLayer(
                    alignment: Alignment.bottomLeft,
                    expandedBuilder: (context) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _EnlaceAtribucion(
                            texto: '© OpenStreetMap contributors',
                            alTocar: () => _abrir(
                              'https://www.openstreetmap.org/copyright',
                            ),
                          ),
                          if (controlador.fuente == FuenteRadar.rainViewer)
                            _EnlaceAtribucion(
                              texto: 'RainViewer',
                              alTocar: () =>
                                  _abrir('https://www.rainviewer.com/'),
                            ),
                          if (controlador.fuente == FuenteRadar.aemet)
                            _EnlaceAtribucion(
                              texto: '© AEMET',
                              alTocar: () =>
                                  _abrir('https://www.aemet.es/es/nota_legal'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 10,
                right: 10,
                child: FloatingActionButton.small(
                  heroTag: 'ubicacion-mapa',
                  tooltip: 'Centrar en mi ubicación',
                  onPressed: _centrando ? null : _irAUbicacion,
                  child: _centrando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                ),
              ),
              if (controlador.cargando ||
                  (controlador.fuente == FuenteRadar.aemet &&
                      controlador.cargandoAemet))
                const Positioned(
                  top: 12,
                  left: 12,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text('Cargando radar…'),
                        ],
                      ),
                    ),
                  ),
                ),
              if (controlador.fuente == FuenteRadar.rainViewer &&
                  marcoRain == null &&
                  !controlador.cargando)
                const Positioned(
                  bottom: 12,
                  left: 12,
                  right: 72,
                  child: EstadoVacio(
                    icono: Icons.radar,
                    titulo: 'Radar no disponible',
                    mensaje:
                        'No se han podido cargar los fotogramas de RainViewer. '
                        'El mapa base sigue funcionando.',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EnlaceAtribucion extends StatelessWidget {
  const _EnlaceAtribucion({required this.texto, required this.alTocar});

  final String texto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return InkWell(
      onTap: alTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          texto,
          style: tema.textTheme.labelMedium?.copyWith(
            color: tema.colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
