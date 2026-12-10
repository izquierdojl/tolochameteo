import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/widgets/escena_cielo.dart';
import '../../../../core/widgets/pildora_dato.dart';
import '../../../../core/widgets/pildora_viento.dart';
import 'periodos_dia.dart';
import 'rango_termico_semanal.dart';

class TarjetaDia extends StatelessWidget {
  const TarjetaDia({
    super.key,
    required this.dia,
    required this.indice,
    this.rangoSemanal,
  });

  final DiaPrevision dia;
  final int indice;
  final RangoTermico? rangoSemanal;

  String get _titulo {
    if (indice == 0) return 'Hoy';
    if (indice == 1) return 'Mañana';
    return formatearDiaSemana(dia.fecha);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final periodos = periodosVisibles(dia);
    final adicionales = _pildorasAdicionales(
      dia,
      tienePeriodos: periodos.isNotEmpty,
    );
    final tieneDetalle =
        dia.descripcionCielo.isNotEmpty ||
        periodos.isNotEmpty ||
        dia.temperaturasHora.isNotEmpty ||
        adicionales.isNotEmpty;
    final esHoy = indice == 0;
    final resumen = _ResumenDia(
      dia: dia,
      titulo: _titulo,
      esHoy: esHoy,
      rangoSemanal: rangoSemanal,
    );

    if (!tieneDetalle) {
      return Card(
        shape: esHoy ? _formaHoy(tema) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: resumen,
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: esHoy ? _formaHoy(tema) : null,
      child: Theme(
        data: tema.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: tema.colorScheme.onSurfaceVariant,
          collapsedIconColor: tema.colorScheme.onSurfaceVariant,
          title: resumen,
          children: [
            _DetalleDia(dia: dia, periodos: periodos, adicionales: adicionales),
          ],
        ),
      ),
    );
  }
}

ShapeBorder _formaHoy(ThemeData tema) => RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(16),
  side: BorderSide(color: tema.colorScheme.primary.withValues(alpha: 0.55)),
);

class _ResumenDia extends StatelessWidget {
  const _ResumenDia({
    required this.dia,
    required this.titulo,
    required this.esHoy,
    required this.rangoSemanal,
  });

  final DiaPrevision dia;
  final String titulo;
  final bool esHoy;
  final RangoTermico? rangoSemanal;

  @override
  Widget build(BuildContext context) {
    final tempMax = dia.tempMax;
    final tempMin = dia.tempMin;
    final probabilidad = dia.probabilidadPrecipitacion;
    final viento = dia.vientoPrincipal;
    final mostrarBarra =
        tempMax != null &&
        tempMin != null &&
        tempMax > tempMin &&
        rangoSemanal?.valido == true;
    final indicadores = <Widget>[
      if (probabilidad != null)
        _IndicadorPrecipitacion(probabilidad: probabilidad),
      if (viento != null &&
          (viento.velocidad != null || viento.direccion.isNotEmpty))
        _IndicadorVientoResumen(viento: viento),
    ];
    final derecha = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < indicadores.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          indicadores[i],
        ],
        if (indicadores.isNotEmpty) const SizedBox(width: 10),
        _TemperaturasDia(tempMax: tempMax, tempMin: tempMin),
        const SizedBox(width: 6),
        EscenaCielo(
          codigo: dia.codigoCielo,
          descripcion: dia.descripcionCielo,
          tamano: 34,
        ),
      ],
    );
    final fila = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: _TituloFecha(dia: dia, titulo: titulo, esHoy: esHoy),
          ),
        ),
        Flexible(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: derecha,
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fila,
        if (mostrarBarra) ...[
          const SizedBox(height: 8),
          BarraRangoTermico(
            minimoDia: tempMin,
            maximoDia: tempMax,
            semana: rangoSemanal,
          ),
        ],
      ],
    );
  }
}

class _TituloFecha extends StatelessWidget {
  const _TituloFecha({
    required this.dia,
    required this.titulo,
    required this.esHoy,
  });

  final DiaPrevision dia;
  final String titulo;
  final bool esHoy;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          titulo,
          style: tema.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: esHoy ? tema.colorScheme.primary : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '· ${formatearDiaMesCorto(dia.fecha)}',
          style: tema.textTheme.bodyMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TemperaturasDia extends StatelessWidget {
  const _TemperaturasDia({required this.tempMax, required this.tempMin});

  final double? tempMax;
  final double? tempMin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          formatearTemperatura(tempMax),
          style: tema.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colores.tempMax,
          ),
        ),
        Text(
          ' / ',
          style: tema.textTheme.bodyMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          formatearTemperatura(tempMin),
          style: tema.textTheme.bodyLarge?.copyWith(
            color: colores.tempMin,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _IndicadorPrecipitacion extends StatelessWidget {
  const _IndicadorPrecipitacion({required this.probabilidad});

  final int probabilidad;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.water_drop_outlined, size: 13, color: colores.precipitacion),
        const SizedBox(width: 3),
        Text(
          formatearProbabilidad(probabilidad.toDouble()),
          style: tema.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _IndicadorVientoResumen extends StatelessWidget {
  const _IndicadorVientoResumen({required this.viento});

  final PeriodoViento viento;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final grados = gradosDesdeRumbo(viento.direccion);
    final velocidad = viento.velocidad;
    return Semantics(
      label:
          'Viento: ${formatearViento(velocidad, direccion: viento.direccion)}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (grados != null)
            Transform.rotate(
              angle: anguloFlechaViento(grados) * math.pi / 180,
              child: Icon(Icons.navigation, size: 14, color: colores.viento),
            )
          else
            Icon(Icons.air, size: 14, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(width: 3),
          Text(
            formatearVelocidadCorta(velocidad),
            style: tema.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetalleDia extends StatelessWidget {
  const _DetalleDia({
    required this.dia,
    required this.periodos,
    required this.adicionales,
  });

  final DiaPrevision dia;
  final List<PeriodoDia> periodos;
  final List<Widget> adicionales;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final hijos = <Widget>[];

    if (dia.descripcionCielo.isNotEmpty) {
      hijos.add(Text(dia.descripcionCielo, style: tema.textTheme.bodyMedium));
    }
    if (periodos.isNotEmpty) {
      if (hijos.isNotEmpty) hijos.add(const SizedBox(height: 12));
      hijos.add(const _TituloSeccion(texto: 'Por periodos'));
      hijos.add(const SizedBox(height: 6));
      for (var i = 0; i < periodos.length; i++) {
        if (i > 0) hijos.add(const SizedBox(height: 8));
        hijos.add(_TarjetaPeriodo(periodo: periodos[i]));
      }
    }
    if (dia.temperaturasHora.isNotEmpty) {
      if (hijos.isNotEmpty) hijos.add(const SizedBox(height: 12));
      hijos.add(_FranjaTemperaturas(dia: dia));
    }
    if (adicionales.isNotEmpty) {
      if (hijos.isNotEmpty) hijos.add(const SizedBox(height: 12));
      hijos.add(const _TituloSeccion(texto: 'Más datos del día'));
      hijos.add(const SizedBox(height: 6));
      hijos.add(Wrap(spacing: 8, runSpacing: 6, children: adicionales));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: hijos,
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Text(
      texto,
      style: tema.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

List<Widget> _pildorasAdicionales(
  DiaPrevision dia, {
  required bool tienePeriodos,
}) {
  return [
    if (!tienePeriodos && dia.rachaMaxima != null)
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
            'Humedad ${formatearHumedad(dia.humedadMax?.toDouble())} / ${formatearHumedad(dia.humedadMin?.toDouble())}',
      ),
    if (dia.uvMax != null)
      PildoraDato(icono: Icons.wb_sunny_outlined, texto: 'UV ${dia.uvMax}'),
    if (!tienePeriodos && dia.cotaNievePrincipal != null)
      PildoraDato(
        icono: Icons.ac_unit,
        texto: 'Cota ${formatearCota(dia.cotaNievePrincipal)}',
      ),
  ];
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
    final descripcion = periodo.descripcionCielo;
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
                    if (descripcion.isNotEmpty)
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
