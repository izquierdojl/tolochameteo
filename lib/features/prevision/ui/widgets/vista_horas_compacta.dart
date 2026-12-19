import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/iconos_meteo.dart';
import 'franjas_horas.dart';

class VistaHorasCompacta extends StatefulWidget {
  const VistaHorasCompacta({super.key, required this.horas, this.referencia});

  final List<HoraPrevision> horas;
  final DateTime? referencia;

  @override
  State<VistaHorasCompacta> createState() => _VistaHorasCompactaState();
}

class _VistaHorasCompactaState extends State<VistaHorasCompacta> {
  late List<FranjaHoras> _franjas;
  final Set<String> _franjasAbiertas = {};
  final Set<DateTime> _horasAbiertas = {};

  @override
  void initState() {
    super.initState();
    _franjas = agruparEnFranjas(widget.horas);
    if (_franjas.isNotEmpty) _franjasAbiertas.add(_franjas.first.clave);
  }

  @override
  void didUpdateWidget(covariant VistaHorasCompacta anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.horas != widget.horas) {
      _franjas = agruparEnFranjas(widget.horas);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final hijos = <Widget>[];
    DateTime? diaActual;
    for (final franja in _franjas) {
      if (diaActual != franja.dia) {
        diaActual = franja.dia;
        hijos.add(
          Container(
            key: ValueKey(
              'banda-dia-${franja.dia.year}-${franja.dia.month}-${franja.dia.day}',
            ),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            color: tema.colorScheme.surfaceContainerHigh,
            child: Text(
              formatearDiaRelativo(franja.dia, referencia: widget.referencia),
              style: tema.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: tema.colorScheme.primary,
              ),
            ),
          ),
        );
      }
      final abierta = _franjasAbiertas.contains(franja.clave);
      hijos.add(
        _ResumenFranja(
          franja: franja,
          abierta: abierta,
          alTocar: () => setState(() {
            if (!_franjasAbiertas.remove(franja.clave)) {
              _franjasAbiertas.add(franja.clave);
            }
          }),
        ),
      );
      if (abierta) {
        for (final hora in franja.horas) {
          hijos.add(
            _FilaHora(
              hora: hora,
              abierta: _horasAbiertas.contains(hora.fechaHora),
              alTocar: () => setState(() {
                if (!_horasAbiertas.remove(hora.fechaHora)) {
                  _horasAbiertas.add(hora.fechaHora);
                }
              }),
            ),
          );
        }
      }
    }
    return Column(children: hijos);
  }
}

class _ResumenFranja extends StatelessWidget {
  const _ResumenFranja({
    required this.franja,
    required this.abierta,
    required this.alTocar,
  });

  final FranjaHoras franja;
  final bool abierta;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final cielo = franja.representativa;
    final temperaturas = franja.temperaturaMin == null
        ? '—'
        : '${formatearTemperatura(franja.temperaturaMin)} / '
              '${formatearTemperatura(franja.temperaturaMax)}';
    return Semantics(
      button: true,
      expanded: abierta,
      child: InkWell(
        key: ValueKey(franja.clave),
        onTap: alTocar,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: tema.colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 76,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      franja.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      franja.etiqueta,
                      maxLines: 1,
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: cielo.descripcionCielo.isEmpty
                    ? 'Sin descripción'
                    : cielo.descripcionCielo,
                child: Icon(
                  iconoDesdeEstado(cielo.codigoCielo, cielo.descripcionCielo),
                  size: 20,
                  color: tema.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text(
                  temperaturas,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colores.tempMax,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  formatearPrecipitacion(franja.precipitacion),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall,
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  franja.rachaMaxima == null
                      ? '—'
                      : 'racha ${formatearRacha(franja.rachaMaxima)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall,
                ),
              ),
              Icon(
                abierta ? Icons.expand_less : Icons.expand_more,
                size: 20,
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilaHora extends StatelessWidget {
  const _FilaHora({
    required this.hora,
    required this.abierta,
    required this.alTocar,
  });

  final HoraPrevision hora;
  final bool abierta;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final estiloPequeno = tema.textTheme.bodySmall;
    final lluvia = hora.precipitacion == null && hora.probPrecipitacion == null
        ? '—'
        : '${formatearPrecipitacion(hora.precipitacion)}'
              ' · ${formatearProbabilidad(hora.probPrecipitacion)}';
    final viento =
        '${formatearViento(hora.vientoVelocidad, direccion: hora.vientoDireccion)}'
        '${hora.racha == null ? '' : ' · ${formatearRacha(hora.racha)}'}';
    final detalle = <String>[
      'Sensación ${formatearTemperatura(hora.sensacion)}',
      'Humedad ${formatearHumedad(hora.humedad)}',
      if (hora.nieve != null || hora.probNieve != null) ...[
        'Nieve ${formatearPrecipitacion(hora.nieve)}',
        'Prob. nieve ${formatearProbabilidad(hora.probNieve)}',
      ],
    ];

    return InkWell(
      key: ValueKey('hora-compacta-${hora.fechaHora.toIso8601String()}'),
      onTap: alTocar,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        decoration: BoxDecoration(
          color: tema.colorScheme.surfaceContainerLowest,
          border: Border(
            bottom: BorderSide(
              color: tema.colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(
                    formatearHoraCorta(hora.hora),
                    style: estiloPequeno,
                  ),
                ),
                Icon(
                  iconoDesdeEstado(hora.codigoCielo, hora.descripcionCielo),
                  size: 18,
                  color: tema.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 36,
                  child: Text(
                    formatearTemperatura(hora.temperatura),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colores.tempMax,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    lluvia,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: estiloPequeno,
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Text(
                    viento,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: estiloPequeno,
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              alignment: Alignment.topLeft,
              child: abierta
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6, left: 44),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 2,
                        children: [
                          if (hora.descripcionCielo.isNotEmpty)
                            Text(hora.descripcionCielo, style: estiloPequeno),
                          for (final texto in detalle)
                            Text(
                              texto,
                              style: estiloPequeno?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
