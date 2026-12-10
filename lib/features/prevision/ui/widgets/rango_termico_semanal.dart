import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';

@immutable
class RangoTermico {
  const RangoTermico({required this.minimo, required this.maximo})
    : assert(maximo > minimo);

  final double minimo;
  final double maximo;

  bool get valido => maximo > minimo;

  double fraccion(double valor) {
    if (!valido) return 0;
    return ((valor - minimo) / (maximo - minimo)).clamp(0.0, 1.0).toDouble();
  }
}

RangoTermico? rangoTermicoSemanal(List<DiaPrevision> dias) {
  final valores = <double>[
    for (final dia in dias) ...[
      if (dia.tempMin != null) dia.tempMin!,
      if (dia.tempMax != null) dia.tempMax!,
    ],
  ];
  if (valores.length < 2) return null;
  final minimo = valores.reduce(math.min);
  final maximo = valores.reduce(math.max);
  if (maximo <= minimo) return null;
  return RangoTermico(minimo: minimo, maximo: maximo);
}

class BarraRangoTermico extends StatelessWidget {
  const BarraRangoTermico({
    super.key,
    required this.minimoDia,
    required this.maximoDia,
    required this.semana,
    this.altura = 6,
  });

  final double? minimoDia;
  final double? maximoDia;
  final RangoTermico? semana;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final minimo = minimoDia;
    final maximo = maximoDia;
    final rango = semana;
    if (minimo == null ||
        maximo == null ||
        maximo <= minimo ||
        rango == null ||
        !rango.valido) {
      return const SizedBox.shrink();
    }

    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final inicio = rango.fraccion(minimo);
    final fin = rango.fraccion(maximo);

    return Semantics(
      label:
          'Rango del día de ${formatearTemperatura(minimo)} a '
          '${formatearTemperatura(maximo)}; '
          'semana de ${formatearTemperatura(rango.minimo)} a '
          '${formatearTemperatura(rango.maximo)}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = constraints.maxWidth;
          final izquierda = inicio * ancho;
          final derecha = fin * ancho;
          final anchoRango = math.max(
            derecha - izquierda,
            math.min(6.0, ancho),
          );
          final izquierdaSegura = math.min(
            izquierda,
            math.max(0.0, ancho - anchoRango),
          );
          return SizedBox(
            height: altura,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tema.colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Positioned(
                  left: izquierdaSegura,
                  width: anchoRango,
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colores.tempMin, colores.tempMax],
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
