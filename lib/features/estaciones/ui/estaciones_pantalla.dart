import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/models/estacion.dart';
import '../../../core/models/favorito.dart';
import '../../../core/models/observacion.dart';
import '../../../core/models/prevision.dart';
import '../../../core/utilidades/formato.dart';
import '../../../core/widgets/estados.dart';
import '../../configuracion/ui/configuracion_controller.dart';
import '../../favoritos/ui/favoritos_controller.dart';
import '../../prevision/ui/widgets/grafico_horas.dart';
import 'observacion_controller.dart';
import 'widgets/rejilla_datos_actuales.dart';
import 'widgets/seccion_climatologia.dart';
import 'widgets/tabla_observaciones_estacion.dart';

class EstacionesPantalla extends StatefulWidget {
  const EstacionesPantalla({
    super.key,
    required this.alExplorar,
    required this.alAjustes,
  });

  final VoidCallback alExplorar;
  final VoidCallback alAjustes;

  @override
  State<EstacionesPantalla> createState() => _EstacionesPantallaState();
}

class _EstacionesPantallaState extends State<EstacionesPantalla> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controlador = context.read<ObservacionController>();
      final favoritos = context.read<FavoritosController>();
      final config = context.read<ConfiguracionController>();
      if (controlador.estacion == null &&
          favoritos.estaciones.isNotEmpty &&
          (config.tieneApiKey || config.usarServidor)) {
        controlador.seleccionar(favoritos.estaciones.first.aEstacion());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<ObservacionController>();
    final favoritos = context.watch<FavoritosController>();
    final config = context.watch<ConfiguracionController>();
    final tema = Theme.of(context);
    final estacion = controlador.estacion;
    final favoritosEstaciones = favoritos.estaciones;
    final necesitaClaveLocal = !config.usarServidor && !config.tieneApiKey;
    final necesitaTokenServidor =
        config.usarServidor && config.servidorToken.trim().isEmpty;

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
                      'Estaciones',
                      style: tema.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Datos observados por la red de AEMET.',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Recargar',
                onPressed: controlador.cargando ? null : controlador.recargar,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (necesitaClaveLocal) ...[
            EstadoVacio(
              icono: Icons.vpn_key_outlined,
              titulo: 'Clave de AEMET necesaria',
              mensaje:
                  'La previsión funciona sin clave, pero las observaciones de '
                  'las estaciones necesitan una clave gratuita de AEMET '
                  'OpenData o un servidor central configurado.',
              accionTexto: 'Abrir Ajustes',
              alAccion: widget.alAjustes,
            ),
            const SizedBox(height: 12),
          ],
          if (necesitaTokenServidor) ...[
            EstadoVacio(
              icono: Icons.dns_outlined,
              titulo: 'Token del servidor necesario',
              mensaje:
                  'El modo servidor está activo, pero falta el token familiar '
                  'para consultar las estaciones.',
              accionTexto: 'Abrir Ajustes',
              alAccion: widget.alAjustes,
            ),
            const SizedBox(height: 12),
          ],
          if (estacion == null)
            EstadoVacio(
              icono: Icons.sensors,
              titulo: 'Elige una estación',
              mensaje:
                  'Busca estaciones por nombre, provincia, comunidad o cerca '
                  'de ti, y guárdalas en favoritos.',
              accionTexto: 'Explorar estaciones',
              alAccion: widget.alExplorar,
            )
          else ...[
            if (favoritosEstaciones.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DropdownButtonFormField<String>(
                  initialValue:
                      favoritosEstaciones.any(
                        (favorito) => favorito.id == estacion.id,
                      )
                      ? estacion.id
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Estación favorita',
                    prefixIcon: Icon(Icons.star_outline),
                  ),
                  hint: Text(estacion.etiqueta),
                  items: [
                    for (final favorito in favoritosEstaciones)
                      DropdownMenuItem(
                        value: favorito.id,
                        child: Text(favorito.etiqueta),
                      ),
                  ],
                  onChanged: (valor) {
                    if (valor == null) return;
                    final favorito = favoritosEstaciones.firstWhere(
                      (elemento) => elemento.id == valor,
                    );
                    controlador.seleccionar(favorito.aEstacion());
                  },
                ),
              ),
            _CabeceraEstacion(
              estacion: estacion,
              esFavorito: favoritos.esFavorito(
                TipoFavorito.estacion,
                estacion.id,
              ),
              alAlternarFavorito: () async {
                await favoritos.alternarEstacion(estacion);
                if (!context.mounted) return;
                final ahora = favoritos.esFavorito(
                  TipoFavorito.estacion,
                  estacion.id,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ahora
                          ? '${estacion.nombre} añadida a favoritos.'
                          : '${estacion.nombre} quitada de favoritos.',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            if (!necesitaClaveLocal && !necesitaTokenServidor)
              _ContenidoEstacion(controlador: controlador),
          ],
        ],
      ),
    );
  }
}

class _CabeceraEstacion extends StatelessWidget {
  const _CabeceraEstacion({
    required this.estacion,
    required this.esFavorito,
    required this.alAlternarFavorito,
  });

  final Estacion estacion;
  final bool esFavorito;
  final VoidCallback alAlternarFavorito;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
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
                    estacion.nombre,
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${estacion.provincia} · ${estacion.comunidad}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Indicativo ${estacion.id} · ${estacion.altitud} m',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: esFavorito
                  ? 'Quitar de favoritos'
                  : 'Añadir a favoritos',
              onPressed: alAlternarFavorito,
              icon: Icon(
                esFavorito ? Icons.star : Icons.star_border,
                color: tema.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContenidoEstacion extends StatelessWidget {
  const _ContenidoEstacion({required this.controlador});

  final ObservacionController controlador;

  @override
  Widget build(BuildContext context) {
    if (controlador.cargando && controlador.observaciones.isEmpty) {
      return const EstadoCargando(mensaje: 'Consultando la estación…');
    }
    if (controlador.error != null && controlador.observaciones.isEmpty) {
      return EstadoError(
        mensaje: controlador.error!,
        alReintentar: controlador.recargar,
      );
    }
    final ultima = controlador.ultima;
    if (ultima == null) {
      return const EstadoVacio(
        icono: Icons.sensors_off,
        titulo: 'Sin observaciones',
        mensaje: 'AEMET no ha devuelto datos recientes para esta estación.',
      );
    }

    final horas = controlador.observaciones
        .map(
          (observacion) => HoraPrevision(
            fechaHora: observacion.fecha,
            temperatura: observacion.temperatura,
            humedad: observacion.humedad,
            precipitacion: observacion.precipitacion,
            vientoDireccion: formatearDireccionGrados(
              observacion.vientoDireccion,
            ),
            vientoVelocidad: observacion.vientoVelocidad,
            racha: observacion.rachaMax,
          ),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TarjetaAhora(observacion: ultima),
        const SizedBox(height: 12),
        if (horas.length > 1) ...[
          GraficoHoras(horas: horas),
          const SizedBox(height: 12),
        ],
        TablaObservacionesEstacion(observaciones: controlador.observaciones),
        const SizedBox(height: 12),
        SeccionClimatologia(
          diasValidados: controlador.climatologia,
          diasRecientes: controlador.diasRecientes,
          elaboradoReciente: controlador.elaboradoReciente,
        ),
        if (controlador.error != null) ...[
          const SizedBox(height: 12),
          EstadoError(
            mensaje: controlador.error!,
            alReintentar: controlador.recargar,
          ),
        ],
      ],
    );
  }
}

class _TarjetaAhora extends StatelessWidget {
  const _TarjetaAhora({required this.observacion});

  final Observacion observacion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final viento = formatearViento(
      observacion.vientoVelocidad,
      direccion: formatearDireccionGrados(observacion.vientoDireccion),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.thermostat, color: tema.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ahora en ${observacion.ubicacion}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatearHoraDato(observacion.fecha),
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatearTemperatura(observacion.temperatura),
                  style: tema.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tema.colorScheme.tertiary,
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Sens. ${formatearTemperatura(observacion.sensacion)}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ChipFuente(
                    texto: 'AEMET · ${observacion.idema}',
                    icono: Icons.sensors,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            RejillaDatosActuales(
              datos: [
                DatoActual(
                  icono: Icons.opacity,
                  etiqueta: 'Humedad',
                  valor: formatearHumedad(observacion.humedad),
                ),
                DatoActual(icono: Icons.air, etiqueta: 'Viento', valor: viento),
                DatoActual(
                  icono: Icons.speed,
                  etiqueta: 'Racha',
                  valor: formatearRacha(observacion.rachaMax),
                ),
                DatoActual(
                  icono: Icons.water_drop_outlined,
                  etiqueta: 'Precipitación',
                  valor: formatearPrecipitacion(observacion.precipitacion),
                ),
                DatoActual(
                  icono: Icons.ac_unit,
                  etiqueta: 'Nieve',
                  valor: formatearPrecipitacion(observacion.nieve),
                ),
                DatoActual(
                  icono: Icons.compress,
                  etiqueta: 'Presión',
                  valor: observacion.presion == null
                      ? '—'
                      : '${observacion.presion!.round()} hPa',
                ),
                DatoActual(
                  icono: Icons.visibility_outlined,
                  etiqueta: 'Visibilidad',
                  valor: observacion.visibilidad == null
                      ? '—'
                      : '${observacion.visibilidad!.round()} m',
                ),
                DatoActual(
                  icono: Icons.wb_sunny_outlined,
                  etiqueta: 'Insolación',
                  valor: observacion.insolacion == null
                      ? '—'
                      : '${observacion.insolacion!.toStringAsFixed(1)} h',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
