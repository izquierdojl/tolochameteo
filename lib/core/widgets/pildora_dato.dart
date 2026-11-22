import 'package:material_ui/material_ui.dart';

class PildoraDato extends StatelessWidget {
  const PildoraDato({
    super.key,
    required this.icono,
    required this.texto,
    this.colorIcono,
    this.colorFondo,
  });

  final IconData icono;
  final String texto;
  final Color? colorIcono;
  final Color? colorFondo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorFondo ?? tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icono,
            size: 15,
            color: colorIcono ?? tema.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(texto, style: tema.textTheme.labelSmall),
        ],
      ),
    );
  }
}
