import 'package:material_ui/material_ui.dart';

class DatoActual {
  const DatoActual({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    this.colorIcono,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;
  final Color? colorIcono;
}

class RejillaDatosActuales extends StatelessWidget {
  const RejillaDatosActuales({
    super.key,
    required this.datos,
    this.espacio = 8,
  });

  final List<DatoActual> datos;
  final double espacio;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final ancho = constraints.maxWidth;
        final columnas = ancho >= 720
            ? 4
            : ancho >= 520
            ? 3
            : 2;
        final anchoCelda = (ancho - espacio * (columnas - 1)) / columnas;

        return Wrap(
          spacing: espacio,
          runSpacing: espacio,
          children: [
            for (final dato in datos)
              SizedBox(
                key: ValueKey('dato-${dato.etiqueta}'),
                width: anchoCelda,
                child: _CeldaDato(dato: dato),
              ),
          ],
        );
      },
    );
  }
}

class _CeldaDato extends StatelessWidget {
  const _CeldaDato({required this.dato});

  final DatoActual dato;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            dato.icono,
            size: 17,
            color: dato.colorIcono ?? tema.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dato.etiqueta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  dato.valor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
