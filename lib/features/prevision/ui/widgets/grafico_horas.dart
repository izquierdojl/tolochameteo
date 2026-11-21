import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';

class GraficoHoras extends StatelessWidget {
  const GraficoHoras({super.key, required this.horas});

  final List<HoraPrevision> horas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final conTemperatura = horas
        .where((hora) => hora.temperatura != null)
        .toList();
    if (conTemperatura.isEmpty) {
      return const SizedBox.shrink();
    }

    final temperaturas = conTemperatura
        .map((hora) => hora.temperatura!)
        .toList();
    final minima = temperaturas.reduce(math.min) - 2;
    final maxima = temperaturas.reduce(math.max) + 2;
    final rango = (maxima - minima).clamp(4, 60).toDouble();
    final intervalo = math.max(1, (rango / 4).ceil()).toDouble();
    final ancho = math.max(340.0, horas.length * 26.0);
    final colores = tema.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.show_chart,
                    size: 18,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Temperatura y precipitación',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 210,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: ancho,
                  child: LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: (horas.length - 1).toDouble(),
                      minY: minima,
                      maxY: maxima,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: intervalo,
                        getDrawingHorizontalLine: (valor) => FlLine(
                          color: colores.outlineVariant.withValues(alpha: 0.35),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 34,
                            interval: intervalo,
                            getTitlesWidget: (valor, meta) => Text(
                              '${valor.round()}°',
                              style: tema.textTheme.labelSmall?.copyWith(
                                color: colores.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 26,
                            interval: 6,
                            getTitlesWidget: (valor, meta) {
                              final indice = valor.round();
                              if (indice < 0 || indice >= horas.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  formatearHoraCorta(
                                    horas[indice].fechaHora.hour,
                                  ),
                                  style: tema.textTheme.labelSmall?.copyWith(
                                    color: colores.onSurfaceVariant,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (var i = 0; i < horas.length; i++)
                              if (horas[i].temperatura != null)
                                FlSpot(i.toDouble(), horas[i].temperatura!),
                          ],
                          isCurved: true,
                          curveSmoothness: 0.25,
                          barWidth: 2.6,
                          color: tema.colorScheme.primary,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: tema.colorScheme.primary.withValues(
                              alpha: 0.10,
                            ),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) => colores.inverseSurface,
                          getTooltipItems: (puntos) => puntos.map((punto) {
                            final indice = punto.x.round();
                            final hora = indice >= 0 && indice < horas.length
                                ? horas[indice]
                                : null;
                            final texto = hora == null
                                ? '${punto.y.round()}°'
                                : '${formatearHora(hora.fechaHora)} · ${punto.y.round()}°';
                            return LineTooltipItem(
                              texto,
                              TextStyle(
                                color: colores.onInverseSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 92,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: ancho,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: math
                          .max(
                            1,
                            horas
                                .map((hora) => hora.precipitacion ?? 0)
                                .fold<double>(0, (a, b) => math.max(a, b)),
                          )
                          .toDouble(),
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => colores.inverseSurface,
                          getTooltipItem: (grupo, indiceGrupo, barra, indiceBarra) {
                            final hora = grupo.x < horas.length
                                ? horas[grupo.x]
                                : null;
                            return BarTooltipItem(
                              hora == null
                                  ? formatearPrecipitacion(barra.toY)
                                  : '${formatearHora(hora.fechaHora)}\n${formatearPrecipitacion(barra.toY)}',
                              TextStyle(
                                color: colores.onInverseSurface,
                                fontSize: 12,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 18,
                            interval: 6,
                            getTitlesWidget: (valor, meta) {
                              final indice = valor.round();
                              if (indice < 0 || indice >= horas.length) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                '${horas[indice].fechaHora.hour}h',
                                style: tema.textTheme.labelSmall?.copyWith(
                                  color: colores.onSurfaceVariant,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      barGroups: [
                        for (var i = 0; i < horas.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: horas[i].precipitacion ?? 0,
                                width: 10,
                                color: tema.colorScheme.tertiary,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(3),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
