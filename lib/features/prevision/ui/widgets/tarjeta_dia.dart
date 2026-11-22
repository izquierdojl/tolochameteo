import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/widgets/escena_cielo.dart';
import '../../../../core/widgets/pildora_dato.dart';
import '../../../../core/widgets/pildora_viento.dart';
import 'periodos_dia.dart';

class TarjetaDia extends StatelessWidget {
  const TarjetaDia({super.key, required this.dia, required this.indice});

  final DiaPrevision dia;
  final int indice;

  String get _titulo {
    if (indice == 0) return 'Hoy';
    if (indice == 1) return 'Mañana';
    return formatearDiaSemana(dia.fecha);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final periodos = periodosVisibles(dia);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CabeceraDia(dia: dia, titulo: _titulo),
            const SizedBox(height: 10),
            _PildorasResumen(dia: dia),
            if (dia.temperaturasHora.isNotEmpty) ...[
              const SizedBox(height: 12),
              _FranjaTemperaturas(dia: dia),
            ],
            if (periodos.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Por periodos',
                style: tema.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < periodos.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _TarjetaPeriodo(periodo: periodos[i]),
              ],
            ],
            _MasDatos(dia: dia),
          ],
        ),
      ),
    );
  }
}

class _CabeceraDia extends StatelessWidget {
  const _CabeceraDia({required this.dia, required this.titulo});

  final DiaPrevision dia;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    return Column(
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
                    titulo,
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    formatearFechaCorta(dia.fecha),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            EscenaCielo(
              codigo: dia.codigoCielo,
              descripcion: dia.descripcionCielo,
              tamano: 56,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatearTemperatura(dia.tempMax),
                  style: tema.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colores.tempMax,
                  ),
                ),
                Text(
                  formatearTemperatura(dia.tempMin),
                  style: tema.textTheme.titleSmall?.copyWith(
                    color: colores.tempMin,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          dia.descripcionCielo.isEmpty
              ? 'Sin descripción del cielo'
              : dia.descripcionCielo,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: tema.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _PildorasResumen extends StatelessWidget {
  const _PildorasResumen({required this.dia});

  final DiaPrevision dia;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresMeteo;
    final viento = dia.vientoPrincipal;
    final hijos = <Widget>[
      if (dia.probabilidadPrecipitacion != null)
        PildoraDato(
          icono: Icons.water_drop_outlined,
          colorIcono: colores.precipitacion,
          texto: formatearProbabilidad(
            dia.probabilidadPrecipitacion?.toDouble(),
          ),
        ),
      if (viento != null &&
          (viento.velocidad != null || viento.direccion.isNotEmpty))
        PildoraViento(direccion: viento.direccion, velocidad: viento.velocidad),
      if (dia.rachaMaxima != null)
        PildoraDato(
          icono: Icons.speed,
          texto: 'Racha ${formatearRacha(dia.rachaMaxima)}',
        ),
      if (dia.sensMax != null || dia.sensMin != null)
        PildoraDato(
          icono: Icons.thermostat,
          texto:
              'Sens. ${formatearTemperatura(dia.sensMax)} / ${formatearTemperatura(dia.sensMin)}',
        ),
      if (dia.humedadMax != null || dia.humedadMin != null)
        PildoraDato(
          icono: Icons.opacity,
          texto:
              'Hum. ${formatearHumedad(dia.humedadMax?.toDouble())} / ${formatearHumedad(dia.humedadMin?.toDouble())}',
        ),
      if (dia.uvMax != null)
        PildoraDato(icono: Icons.wb_sunny_outlined, texto: 'UV ${dia.uvMax}'),
    ];

    if (hijos.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8, runSpacing: 6, children: hijos);
  }
}

class _FranjaTemperaturas extends StatelessWidget {
  const _FranjaTemperaturas({required this.dia});

  final DiaPrevision dia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 15,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Text(
                  'Temperatura cada 6 h',
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              for (final muestra in dia.temperaturasHora)
                Expanded(
                  child: _MuestraTemperatura(dia: dia, muestra: muestra),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MuestraTemperatura extends StatelessWidget {
  const _MuestraTemperatura({required this.dia, required this.muestra});

  final DiaPrevision dia;
  final MuestraTemperatura muestra;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final bloque = _bloqueParaHora(muestra.hora);
    final cielo = _periodoPorHora(dia.estadoCielo, bloque);
    final descripcion = (cielo?.descripcion ?? '').isNotEmpty
        ? cielo!.descripcion!
        : dia.descripcionCielo;
    final codigo = (cielo?.descripcion ?? '').isNotEmpty
        ? (cielo?.valor?.toInt().toString() ?? dia.codigoCielo)
        : dia.codigoCielo;

    return Column(
      children: [
        Text(
          '${muestra.hora}h',
          style: tema.textTheme.labelSmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        EscenaCielo(codigo: codigo, descripcion: descripcion, tamano: 34),
        const SizedBox(height: 4),
        Text(
          formatearTemperatura(muestra.valor),
          style: tema.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colores.tempMax,
          ),
        ),
      ],
    );
  }
}

class _TarjetaPeriodo extends StatelessWidget {
  const _TarjetaPeriodo({required this.periodo});

  final PeriodoDia periodo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final descripcion = periodo.descripcionCielo.isEmpty
        ? 'Sin descripción del cielo'
        : periodo.descripcionCielo;
    final hijos = <Widget>[
      if (periodo.probabilidadPrecipitacion != null)
        PildoraDato(
          icono: Icons.water_drop_outlined,
          colorIcono: colores.precipitacion,
          colorFondo: tema.colorScheme.surfaceContainer,
          texto: formatearProbabilidad(periodo.probabilidadPrecipitacion),
        ),
      if (periodo.tieneViento)
        PildoraViento(
          direccion: periodo.vientoDireccion,
          velocidad: periodo.vientoVelocidad,
          colorFondo: tema.colorScheme.surfaceContainer,
        ),
      if (periodo.racha != null)
        PildoraDato(
          icono: Icons.speed,
          colorFondo: tema.colorScheme.surfaceContainer,
          texto: 'Racha ${formatearRacha(periodo.racha)}',
        ),
      if (periodo.cotaNieve != null)
        PildoraDato(
          icono: Icons.ac_unit,
          colorFondo: tema.colorScheme.surfaceContainer,
          texto: 'Nieve ${formatearCota(periodo.cotaNieve)}',
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EscenaCielo(
                codigo: periodo.codigoCielo,
                descripcion: periodo.descripcionCielo,
                tamano: 42,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      periodo.etiqueta,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Tooltip(
                      message: descripcion,
                      child: Text(
                        descripcion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hijos.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: hijos),
          ],
        ],
      ),
    );
  }
}

class _MasDatos extends StatelessWidget {
  const _MasDatos({required this.dia});

  final DiaPrevision dia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final hijos = <Widget>[
      if (dia.humedadMax != null || dia.humedadMin != null)
        PildoraDato(
          icono: Icons.opacity,
          texto:
              'Humedad ${formatearHumedad(dia.humedadMax?.toDouble())} / ${formatearHumedad(dia.humedadMin?.toDouble())}',
        ),
      if (dia.uvMax != null)
        PildoraDato(icono: Icons.wb_sunny_outlined, texto: 'UV ${dia.uvMax}'),
      if (dia.cotaNievePrincipal != null)
        PildoraDato(
          icono: Icons.ac_unit,
          texto: 'Cota ${formatearCota(dia.cotaNievePrincipal)}',
        ),
    ];

    if (hijos.isEmpty) return const SizedBox.shrink();
    return Theme(
      data: tema.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        title: Text('Más datos del día', style: tema.textTheme.labelLarge),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(spacing: 8, runSpacing: 6, children: hijos),
          ),
        ],
      ),
    );
  }
}

String _bloqueParaHora(int hora) => switch (hora) {
  6 => '00-06',
  12 => '06-12',
  18 => '12-18',
  24 => '18-24',
  _ => '',
};

PeriodoValor? _periodoPorHora(List<PeriodoValor> valores, String bloque) {
  for (final valor in valores) {
    if (valor.periodo == bloque) return valor;
  }
  return null;
}
