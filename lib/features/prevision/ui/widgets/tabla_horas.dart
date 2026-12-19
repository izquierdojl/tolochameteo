import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/ancho.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/iconos_meteo.dart';
import 'vista_horas_compacta.dart';

class TablaHoras extends StatelessWidget {
  const TablaHoras({super.key, required this.horas, this.referencia});

  final List<HoraPrevision> horas;
  final DateTime? referencia;

  static const _columnas = <_ColumnaHora>[
    _ColumnaHora('Hora', 56, Alignment.centerLeft),
    _ColumnaHora('Cielo', 48, Alignment.center),
    _ColumnaHora('Temp.', 52, Alignment.center),
    _ColumnaHora('Sens.', 52, Alignment.center),
    _ColumnaHora('Hum.', 54, Alignment.center),
    _ColumnaHora('Prec.', 60, Alignment.center),
    _ColumnaHora('P. prec.', 58, Alignment.center),
    _ColumnaHora('Nieve', 54, Alignment.center),
    _ColumnaHora('P. nieve', 58, Alignment.center),
    _ColumnaHora('Viento', 96, Alignment.centerLeft),
    _ColumnaHora('Racha', 78, Alignment.center),
  ];

  static const _anchoTotal = 666.0;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (horas.isEmpty) return const SizedBox.shrink();

    final dias = <DateTime>[];
    for (final hora in horas) {
      if (dias.isEmpty || !esMismoDia(dias.last, hora.fechaHora)) {
        dias.add(hora.fechaHora);
      }
    }
    final cabeceraDias = dias
        .map((dia) => formatearDiaRelativo(dia, referencia: referencia))
        .join(' · ');

    final grupos = <DateTime, List<HoraPrevision>>{};
    for (final hora in horas) {
      final dia = DateTime(
        hora.fechaHora.year,
        hora.fechaHora.month,
        hora.fechaHora.day,
      );
      grupos.putIfAbsent(dia, () => []).add(hora);
    }

    return LayoutBuilder(
      builder: (context, restricciones) {
        final compacto = esAnchoCompacto(restricciones.maxWidth);
        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _titulo(tema, compacto, cabeceraDias),
                const SizedBox(height: 8),
                if (compacto)
                  VistaHorasCompacta(horas: horas, referencia: referencia)
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: _anchoTotal,
                      child: Column(
                        children: [
                          _cabecera(tema),
                          for (final grupo in grupos.entries) ...[
                            _bandaDia(tema, grupo.key),
                            for (final hora in grupo.value)
                              _fila(context, tema, hora),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static const _nota =
      'Hora local. La precipitación y la nieve se acumulan en la hora siguiente.';

  Widget _titulo(ThemeData tema, bool compacto, String cabeceraDias) {
    final titulo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.table_chart_outlined,
          size: 18,
          color: tema.colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'Detalle por horas',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    final dias = Text(
      cabeceraDias,
      key: const ValueKey('tabla-horas-dias'),
      style: tema.textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: tema.colorScheme.primary,
      ),
    );
    if (compacto) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Wrap(
                spacing: 10,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [titulo, dias],
              ),
            ),
            const Tooltip(
              key: ValueKey('tabla-horas-nota'),
              message: _nota,
              triggerMode: TooltipTriggerMode.tap,
              showDuration: Duration(seconds: 5),
              child: Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.info_outline, size: 18),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titulo,
          const SizedBox(height: 4),
          dias,
          const SizedBox(height: 2),
          Text(
            _nota,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cabecera(ThemeData tema) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: [
          for (final columna in _columnas)
            SizedBox(
              width: columna.ancho,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Align(
                  alignment: columna.alineacion,
                  child: Text(
                    columna.etiqueta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bandaDia(ThemeData tema, DateTime dia) {
    return Container(
      key: ValueKey('banda-dia-${dia.year}-${dia.month}-${dia.day}'),
      width: _anchoTotal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: tema.colorScheme.surfaceContainerHigh,
      child: Text(
        formatearDiaRelativo(dia, referencia: referencia),
        style: tema.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: tema.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _fila(BuildContext context, ThemeData tema, HoraPrevision hora) {
    final colores = context.coloresMeteo;
    final celdas = <Widget>[
      _celda(_columnas[0], Text(formatearHoraCorta(hora.hora))),
      _celda(
        _columnas[1],
        Tooltip(
          message: hora.descripcionCielo.isEmpty
              ? 'Sin descripción'
              : hora.descripcionCielo,
          child: Icon(
            iconoDesdeEstado(hora.codigoCielo, hora.descripcionCielo),
            size: 18,
            color: tema.colorScheme.primary,
          ),
        ),
      ),
      _celda(
        _columnas[2],
        Text(
          formatearTemperatura(hora.temperatura),
          style: TextStyle(fontWeight: FontWeight.w700, color: colores.tempMax),
        ),
      ),
      _celda(_columnas[3], Text(formatearTemperatura(hora.sensacion))),
      _celda(_columnas[4], Text(formatearHumedad(hora.humedad))),
      _celda(_columnas[5], Text(formatearPrecipitacion(hora.precipitacion))),
      _celda(_columnas[6], Text(formatearProbabilidad(hora.probPrecipitacion))),
      _celda(_columnas[7], Text(formatearPrecipitacion(hora.nieve))),
      _celda(_columnas[8], Text(formatearProbabilidad(hora.probNieve))),
      _celda(
        _columnas[9],
        Text(
          formatearViento(
            hora.vientoVelocidad,
            direccion: hora.vientoDireccion,
          ),
        ),
      ),
      _celda(_columnas[10], Text(formatearRacha(hora.racha))),
    ];

    return Container(
      key: ValueKey('fila-hora-${hora.fechaHora.toIso8601String()}'),
      height: 36,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: tema.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(children: celdas),
    );
  }

  Widget _celda(_ColumnaHora columna, Widget hijo) {
    return SizedBox(
      width: columna.ancho,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Align(
          alignment: columna.alineacion,
          child: DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: hijo,
          ),
        ),
      ),
    );
  }
}

class _ColumnaHora {
  const _ColumnaHora(this.etiqueta, this.ancho, this.alineacion);

  final String etiqueta;
  final double ancho;
  final Alignment alineacion;
}
