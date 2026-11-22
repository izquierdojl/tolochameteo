import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../utilidades/formato.dart';

class FlechaViento extends StatelessWidget {
  const FlechaViento({
    super.key,
    this.grados,
    this.direccion = '',
    this.velocidad,
    this.tamano = 30,
  });

  final double? grados;
  final String direccion;
  final double? velocidad;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final rumboTexto = direccion.trim().toUpperCase();
    final sinRumbo =
        rumboTexto.isEmpty ||
        rumboTexto == 'C' ||
        rumboTexto == 'CALMA' ||
        rumboTexto == '—';
    final gradosEfectivos =
        grados ?? (sinRumbo ? null : gradosDesdeRumbo(direccion));
    final rumboCalculado = formatearDireccionGrados(gradosEfectivos);
    final rumbo = rumboCalculado.isNotEmpty
        ? rumboCalculado
        : (sinRumbo ? '' : direccion.trim());
    final calma =
        gradosEfectivos == null && (velocidad == null || velocidad == 0);
    final texto = calma
        ? 'Calma'
        : velocidad == null
        ? (rumbo.isEmpty ? '—' : rumbo)
        : formatearViento(velocidad, direccion: rumbo);

    return Semantics(
      label: 'Viento: $texto',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (gradosEfectivos != null)
            Transform.rotate(
              key: const ValueKey('flecha-viento'),
              angle: anguloFlechaViento(gradosEfectivos) * math.pi / 180,
              child: Icon(
                Icons.navigation,
                size: tamano * 0.7,
                color: colores.viento,
              ),
            )
          else
            Icon(
              Icons.air,
              size: tamano * 0.7,
              color: tema.colorScheme.onSurfaceVariant,
            ),
          const SizedBox(width: 6),
          Text(
            texto,
            style: tema.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
