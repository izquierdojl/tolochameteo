import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/models/favorito.dart';
import '../../../core/models/observacion.dart';
import '../../../core/models/prevision.dart';
import '../../../core/utilidades/formato.dart';
import '../../../core/utilidades/iconos_meteo.dart';
import '../../../core/widgets/estados.dart';
import '../../configuracion/ui/configuracion_controller.dart';
import '../../favoritos/ui/favoritos_controller.dart';
import 'inicio_controller.dart';

class InicioPantalla extends StatefulWidget {
  const InicioPantalla({
    super.key,
    required this.alVerMunicipio,
    required this.alVerEstacion,
    required this.alExplorar,
    required this.alAjustes,
  });

  final void Function(Favorito favorito) alVerMunicipio;
  final void Function(Favorito favorito) alVerEstacion;
  final void Function(TipoFavorito tipo) alExplorar;
  final VoidCallback alAjustes;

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
    final tema = Theme.of(context);
    final hayFavoritos =
        favoritos.municipios.isNotEmpty || favoritos.estaciones.isNotEmpty;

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
            if (!config.usarServidor &&
                !config.tieneApiKey &&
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
                    'Añade una clave gratuita en Ajustes para ver los datos '
                    'observados de tus estaciones favoritas.',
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
              for (final favorito in favoritos.municipios) ...[
                _TarjetaMunicipio(
                  favorito: favorito,
                  resumen: inicio.resumenesMunicipios[favorito.clave],
                  error: inicio.errores[favorito.clave],
                  cargando: inicio.cargando,
                  alAbrir: () => widget.alVerMunicipio(favorito),
                  alQuitar: () async {
                    await favoritos.quitar(favorito);
                  },
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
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
              for (final favorito in favoritos.estaciones) ...[
                _TarjetaEstacion(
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
                const SizedBox(height: 10),
              ],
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

class _TarjetaMunicipio extends StatelessWidget {
  const _TarjetaMunicipio({
    required this.favorito,
    required this.resumen,
    required this.error,
    required this.cargando,
    required this.alAbrir,
    required this.alQuitar,
  });

  final Favorito favorito;
  final PrevisionMunicipio? resumen;
  final String? error;
  final bool cargando;
  final VoidCallback alAbrir;
  final VoidCallback alQuitar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final dia = resumen?.dias.isNotEmpty == true ? resumen!.dias.first : null;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: alAbrir,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              Icon(
                dia == null
                    ? Icons.location_city_outlined
                    : iconoDesdeEstado(dia.codigoCielo, dia.descripcionCielo),
                size: 36,
                color: tema.colorScheme.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      favorito.nombre,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${favorito.provincia} · ${favorito.comunidad}',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (dia != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${dia.descripcionCielo.isEmpty ? 'Sin descripción' : dia.descripcionCielo}'
                        ' · Máx. ${formatearTemperatura(dia.tempMax)}'
                        ' · Mín. ${formatearTemperatura(dia.tempMin)}',
                        style: tema.textTheme.bodySmall,
                      ),
                    ] else if (error != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        error!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.error,
                        ),
                      ),
                    ] else if (cargando) ...[
                      const SizedBox(height: 6),
                      const LinearProgressIndicator(minHeight: 2),
                    ],
                  ],
                ),
              ),
              if (dia?.probabilidadPrecipitacion != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Column(
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 16,
                        color: tema.colorScheme.tertiary,
                      ),
                      Text(
                        '${dia!.probabilidadPrecipitacion}%',
                        style: tema.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              IconButton(
                tooltip: 'Quitar de favoritos',
                onPressed: alQuitar,
                icon: const Icon(Icons.star),
                color: tema.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaEstacion extends StatelessWidget {
  const _TarjetaEstacion({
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
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: alAbrir,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: tema.colorScheme.secondaryContainer,
                child: Icon(
                  Icons.sensors,
                  color: tema.colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      favorito.nombre,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${favorito.provincia} · ${favorito.altitud ?? 0} m',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (resumen != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${formatearTemperatura(resumen!.temperatura)} · '
                        'Hum. ${formatearHumedad(resumen!.humedad)} · '
                        'Viento ${formatearViento(resumen!.vientoVelocidad, direccion: formatearDireccionGrados(resumen!.vientoDireccion))}',
                        style: tema.textTheme.bodySmall,
                      ),
                      Text(
                        formatearHoraDato(resumen!.fecha),
                        style: tema.textTheme.labelSmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ] else if (sinClave) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Añade una clave de AEMET para ver sus datos.',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ] else if (error != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        error!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.error,
                        ),
                      ),
                    ] else if (cargando) ...[
                      const SizedBox(height: 6),
                      const LinearProgressIndicator(minHeight: 2),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Quitar de favoritos',
                onPressed: alQuitar,
                icon: const Icon(Icons.star),
                color: tema.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
