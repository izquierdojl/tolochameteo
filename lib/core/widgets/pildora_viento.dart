import 'package:material_ui/material_ui.dart';

import 'flecha_viento.dart';

class PildoraViento extends StatelessWidget {
  const PildoraViento({
    super.key,
    this.grados,
    this.direccion = '',
    this.velocidad,
    this.colorFondo,
  });

  final double? grados;
  final String direccion;
  final double? velocidad;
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
      child: FlechaViento(
        grados: grados,
        direccion: direccion,
        velocidad: velocidad,
      ),
    );
  }
}
