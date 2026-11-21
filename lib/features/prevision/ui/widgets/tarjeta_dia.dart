import 'package:material_ui/material_ui.dart';

import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';
import '../../../../core/utilidades/iconos_meteo.dart';
import '../../../../core/widgets/estados.dart';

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
    final viento = dia.vientoPrincipal;
    final detalle = <Widget>[];

    void anadirPeriodos(
      String titulo,
      List<PeriodoValor> periodos,
      String Function(PeriodoValor) formato,
      IconData icono,
    ) {
      final conDatos = periodos.where((p) {
        return (p.valor != null && p.valor != 0) ||
            (p.descripcion ?? '').isNotEmpty;
      }).toList();
      if (conDatos.isEmpty) return;
      detalle.add(
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(
            titulo,
            style: tema.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
      for (final periodo in conDatos) {
        detalle.add(
          DatoLinea(
            etiqueta: _periodo(periodo.periodo),
            valor: formato(periodo),
            icono: icono,
          ),
        );
      }
    }

    anadirPeriodos(
      'Probabilidad de precipitación',
      dia.probPrecipitacion,
      (p) => formatearProbabilidad(p.valor),
      Icons.water_drop_outlined,
    );
    anadirPeriodos(
      'Estado del cielo',
      dia.estadoCielo,
      (p) => p.descripcion ?? '—',
      Icons.wb_cloudy_outlined,
    );
    anadirPeriodos(
      'Viento',
      dia.viento
          .map(
            (v) => PeriodoValor(
              periodo: v.periodo,
              valor: v.velocidad,
              descripcion: v.direccion,
            ),
          )
          .toList(),
      (p) => formatearViento(p.valor, direccion: p.descripcion ?? ''),
      Icons.air,
    );
    anadirPeriodos(
      'Rachas máximas',
      dia.rachaMax,
      (p) => formatearRacha(p.valor),
      Icons.speed,
    );
    anadirPeriodos(
      'Cota de nieve',
      dia.cotaNieve,
      (p) => formatearCota(p.valor),
      Icons.ac_unit,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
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
                        _titulo,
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
                Icon(
                  iconoDesdeEstado(dia.codigoCielo, dia.descripcionCielo),
                  size: 34,
                  color: tema.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatearTemperatura(dia.tempMax),
                      style: tema.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tema.colorScheme.tertiary,
                      ),
                    ),
                    Text(
                      formatearTemperatura(dia.tempMin),
                      style: tema.textTheme.titleSmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              dia.descripcionCielo.isEmpty
                  ? 'Sin descripción del cielo'
                  : dia.descripcionCielo,
              style: tema.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Pildora(
                  icono: Icons.water_drop_outlined,
                  texto:
                      'Precip. ${formatearProbabilidad(dia.probabilidadPrecipitacion?.toDouble())}',
                ),
                _Pildora(
                  icono: Icons.air,
                  texto: viento == null
                      ? 'Viento —'
                      : formatearViento(
                          viento.velocidad,
                          direccion: viento.direccion,
                        ),
                ),
                _Pildora(
                  icono: Icons.speed,
                  texto: 'Racha ${formatearRacha(dia.rachaMaxima)}',
                ),
                _Pildora(
                  icono: Icons.thermostat,
                  texto:
                      'Sens. ${formatearTemperatura(dia.sensMax)} / ${formatearTemperatura(dia.sensMin)}',
                ),
                _Pildora(
                  icono: Icons.opacity,
                  texto:
                      'Hum. ${formatearHumedad(dia.humedadMax?.toDouble())} / ${formatearHumedad(dia.humedadMin?.toDouble())}',
                ),
                if (dia.uvMax != null)
                  _Pildora(
                    icono: Icons.wb_sunny_outlined,
                    texto: 'UV ${dia.uvMax}',
                  ),
                if (dia.cotaNievePrincipal != null)
                  _Pildora(
                    icono: Icons.ac_unit,
                    texto: 'Nieve ${formatearCota(dia.cotaNievePrincipal)}',
                  ),
              ],
            ),
            if (detalle.isNotEmpty)
              Theme(
                data: tema.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 8),
                  title: Text(
                    'Todos los datos por periodos',
                    style: tema.textTheme.labelLarge,
                  ),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: detalle,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _periodo(String periodo) {
    if (periodo.isEmpty) return 'Periodo';
    if (periodo == '00-24') return 'Todo el día';
    return '$periodo h';
  }
}

class _Pildora extends StatelessWidget {
  const _Pildora({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 15, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(texto, style: tema.textTheme.labelSmall),
        ],
      ),
    );
  }
}
