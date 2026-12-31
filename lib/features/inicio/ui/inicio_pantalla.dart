import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/models/favorito.dart';
import '../../../core/widgets/estados.dart';
import '../../avisos/ui/avisos_controller.dart';
import '../../configuracion/ui/configuracion_controller.dart';
import '../../favoritos/ui/favoritos_controller.dart';
import 'inicio_controller.dart';
import 'widgets/rejilla_tarjetas_inicio.dart';
import 'widgets/resumen_avisos_inicio.dart';
import 'widgets/seccion_ahora.dart';
import 'widgets/tarjeta_estacion_inicio.dart';
import 'widgets/tarjeta_municipio_inicio.dart';

class InicioPantalla extends StatefulWidget {
  const InicioPantalla({
    super.key,
    required this.alVerMunicipio,
    required this.alVerEstacion,
    required this.alExplorar,
    required this.alAjustes,
    required this.alAvisos,
  });

  final void Function(Favorito favorito) alVerMunicipio;
  final void Function(Favorito favorito) alVerEstacion;
  final void Function(TipoFavorito tipo) alExplorar;
  final VoidCallback alAjustes;
  final VoidCallback alAvisos;

  @override
  State<InicioPantalla> createState() => _InicioPantallaState();
}

class _InicioPantallaState extends State<InicioPantalla> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<InicioController>().cargar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final inicio = context.watch<InicioController>();
    final favoritos = context.watch<FavoritosController>();
    final config = context.watch<ConfiguracionController>();
    final avisos = context.watch<AvisosController>();
    final tema = Theme.of(context);
    final hayFavoritos =
        favoritos.municipios.isNotEmpty || favoritos.estaciones.isNotEmpty;
    final avisosVisibles = avisos.activos.isNotEmpty
        ? avisos.activos
        : avisos.proximos;
    final nivelAviso = avisos.nivelMaximo;
    final favoritosAfectados = avisosVisibles
        .expand((aviso) => aviso.favoritos)
        .map((afectado) => afectado.favorito.clave)
        .toSet()
        .length;
    final principal = favoritos.municipioPrincipal;

    return RefreshIndicator(
      onRefresh: inicio.recargar,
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
                      'Inicio',
                      style: tema.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Tu tiempo, a un toque.',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Recargar',
                onPressed: inicio.cargando ? null : inicio.recargar,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (avisosVisibles.isNotEmpty && nivelAviso != null) ...[
            ResumenAvisosInicio(
              total: avisosVisibles.length,
              nivel: nivelAviso,
              favoritos: favoritosAfectados,
              esProximo: avisos.activos.isEmpty,
              alAbrir: widget.alAvisos,
            ),
            const SizedBox(height: 12),
          ],
          if (principal != null) ...[
            SeccionAhora(
              favorito: principal,
              hora: inicio.horaAhora,
              cargando: inicio.cargandoAhora,
              error: inicio.errorAhora,
              alAbrir: () => widget.alVerMunicipio(principal),
            ),
            const SizedBox(height: 12),
          ],
          if (!hayFavoritos)
            EstadoVacio(
              icono: Icons.wb_sunny_outlined,
              titulo: 'Empieza por un favorito',
              mensaje:
                  'Guarda municipios para ver su previsión y estaciones para '
                  'consultar los datos observados por AEMET. También puedes '
                  'buscar por provincia, comunidad o cerca de ti.',
              accionTexto: 'Explorar municipios',
              alAccion: () => widget.alExplorar(TipoFavorito.municipio),
            )
          else ...[
            if (!config.puedeConsultarEstaciones &&
                favoritos.estaciones.isNotEmpty) ...[
              Card(
                color: tema.colorScheme.secondaryContainer,
                child: ListTile(
                  leading: Icon(
                    Icons.vpn_key_outlined,
                    color: tema.colorScheme.onSecondaryContainer,
                  ),
                  title: const Text('Estaciones sin clave de AEMET'),
                  subtitle: const Text(
                    'Añade una clave gratuita o el token de tu servidor en '
                    'Ajustes para ver los datos observados de tus estaciones.',
                  ),
                  trailing: TextButton(
                    onPressed: widget.alAjustes,
                    child: const Text('Ajustes'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (favoritos.municipios.isNotEmpty) ...[
              _TituloSeccion(
                icono: Icons.calendar_month_outlined,
                titulo: 'Previsión',
                accion: TextButton.icon(
                  onPressed: () => widget.alExplorar(TipoFavorito.municipio),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Añadir'),
                ),
              ),
              const SizedBox(height: 8),
              RejillaTarjetasInicio(
                tarjetas: [
                  for (final favorito in favoritos.municipios)
                    TarjetaMunicipioInicio(
                      favorito: favorito,
                      resumen: inicio.resumenesMunicipios[favorito.clave],
                      error: inicio.errores[favorito.clave],
                      cargando: inicio.cargando,
                      esPrincipal: favorito.id == principal?.id,
                      mostrarChincheta: favoritos.municipios.length >= 2,
                      alElegirPrincipal: () =>
                          favoritos.elegirPrincipal(favorito),
                      alAbrir: () => widget.alVerMunicipio(favorito),
                      alQuitar: () async {
                        await favoritos.quitar(favorito);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (favoritos.estaciones.isNotEmpty) ...[
              _TituloSeccion(
                icono: Icons.sensors,
                titulo: 'Estaciones',
                accion: TextButton.icon(
                  onPressed: () => widget.alExplorar(TipoFavorito.estacion),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Añadir'),
                ),
              ),
              const SizedBox(height: 8),
              RejillaTarjetasInicio(
                tarjetas: [
                  for (final favorito in favoritos.estaciones)
                    TarjetaEstacionInicio(
                      favorito: favorito,
                      resumen: inicio.resumenesEstaciones[favorito.clave],
                      error: inicio.errores[favorito.clave],
                      cargando: inicio.cargando,
                      sinClave: inicio.sinClave,
                      alAbrir: () => widget.alVerEstacion(favorito),
                      alQuitar: () async {
                        await favoritos.quitar(favorito);
                      },
                    ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 8),
          Text(
            'Datos de AEMET. Radar de RainViewer. Mapas © OpenStreetMap.',
            style: tema.textTheme.labelSmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion({
    required this.icono,
    required this.titulo,
    required this.accion,
  });

  final IconData icono;
  final String titulo;
  final Widget accion;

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
        const Spacer(),
        accion,
      ],
    );
  }
}
