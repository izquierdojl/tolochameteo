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
        _TablaObservaciones(observaciones: controlador.observaciones),
        const SizedBox(height: 12),
        _TablaClimatologia(dias: controlador.climatologia),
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
                Text(
                  'Ahora en ${observacion.ubicacion}',
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Dato(
                  icono: Icons.opacity,
                  etiqueta: 'Humedad',
                  valor: formatearHumedad(observacion.humedad),
                ),
                _Dato(icono: Icons.air, etiqueta: 'Viento', valor: viento),
                _Dato(
                  icono: Icons.speed,
                  etiqueta: 'Racha',
                  valor: formatearRacha(observacion.rachaMax),
                ),
                _Dato(
                  icono: Icons.water_drop_outlined,
                  etiqueta: 'Precipitación',
                  valor: formatearPrecipitacion(observacion.precipitacion),
                ),
                _Dato(
                  icono: Icons.ac_unit,
                  etiqueta: 'Nieve',
                  valor: formatearPrecipitacion(observacion.nieve),
                ),
                _Dato(
                  icono: Icons.compress,
                  etiqueta: 'Presión',
                  valor: observacion.presion == null
                      ? '—'
                      : '${observacion.presion!.round()} hPa',
                ),
                _Dato(
                  icono: Icons.visibility_outlined,
                  etiqueta: 'Visibilidad',
                  valor: observacion.visibilidad == null
                      ? '—'
                      : '${observacion.visibilidad!.round()} m',
                ),
                _Dato(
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

class _Dato extends StatelessWidget {
  const _Dato({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      width: 158,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icono, size: 18, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  valor,
                  style: tema.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TablaObservaciones extends StatelessWidget {
  const _TablaObservaciones({required this.observaciones});

  final List<Observacion> observaciones;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (observaciones.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Últimas horas',
                style: tema.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                horizontalMargin: 8,
                headingRowHeight: 36,
                dataRowMinHeight: 34,
                dataRowMaxHeight: 40,
                headingTextStyle: tema.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                dataTextStyle: tema.textTheme.bodySmall,
                columns: const [
                  DataColumn(label: Text('Hora')),
                  DataColumn(label: Text('Temp.')),
                  DataColumn(label: Text('Sens.')),
                  DataColumn(label: Text('Hum.')),
                  DataColumn(label: Text('Prec.')),
                  DataColumn(label: Text('Viento')),
                  DataColumn(label: Text('Racha')),
                ],
                rows: [
                  for (final observacion in observaciones)
                    DataRow(
                      cells: [
                        DataCell(Text(formatearHoraDato(observacion.fecha))),
                        DataCell(
                          Text(
                            formatearTemperatura(observacion.temperatura),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: tema.colorScheme.tertiary,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(formatearTemperatura(observacion.sensacion)),
                        ),
                        DataCell(Text(formatearHumedad(observacion.humedad))),
                        DataCell(
                          Text(
                            formatearPrecipitacion(observacion.precipitacion),
                          ),
                        ),
                        DataCell(
                          Text(
                            formatearViento(
                              observacion.vientoVelocidad,
                              direccion: formatearDireccionGrados(
                                observacion.vientoDireccion,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(formatearRacha(observacion.rachaMax))),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TablaClimatologia extends StatelessWidget {
  const _TablaClimatologia({required this.dias});

  final List<ObservacionDiaria> dias;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (dias.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_view_week_outlined,
                    size: 18,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Últimos días',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Valores climatológicos diarios validados por AEMET. '
                'Pueden llegar con unos días de retraso.',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                horizontalMargin: 8,
                headingRowHeight: 36,
                dataRowMinHeight: 34,
                dataRowMaxHeight: 40,
                headingTextStyle: tema.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                dataTextStyle: tema.textTheme.bodySmall,
                columns: const [
                  DataColumn(label: Text('Día')),
                  DataColumn(label: Text('Media')),
                  DataColumn(label: Text('Mín.')),
                  DataColumn(label: Text('Máx.')),
                  DataColumn(label: Text('Prec.')),
                  DataColumn(label: Text('Viento medio')),
                  DataColumn(label: Text('Racha')),
                ],
                rows: [
                  for (final dia in dias)
                    DataRow(
                      cells: [
                        DataCell(Text(formatearFechaCorta(dia.fecha))),
                        DataCell(
                          Text(
                            formatearTemperaturaDecimal(dia.temperaturaMedia),
                          ),
                        ),
                        DataCell(
                          Text(formatearTemperaturaDecimal(dia.temperaturaMin)),
                        ),
                        DataCell(
                          Text(
                            formatearTemperaturaDecimal(dia.temperaturaMax),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: tema.colorScheme.tertiary,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(formatearPrecipitacion(dia.precipitacion)),
                        ),
                        DataCell(
                          Text(
                            dia.vientoMedio == null
                                ? '—'
                                : '${dia.vientoMedio!.toStringAsFixed(1)} m/s',
                          ),
                        ),
                        DataCell(
                          Text(
                            dia.rachaMax == null
                                ? '—'
                                : '${dia.rachaMax!.toStringAsFixed(1)} m/s',
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
