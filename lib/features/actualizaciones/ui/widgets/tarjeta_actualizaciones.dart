import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../actualizaciones_controller.dart';

class TarjetaActualizaciones extends StatelessWidget {
  const TarjetaActualizaciones({super.key});

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<ActualizacionesController>();
    if (!controlador.soportado) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: SwitchListTile(
          secondary: const Icon(Icons.system_update_alt),
          title: const Text('Comprobar actualizaciones al abrir la app'),
          subtitle: const Text(
            'Consulta en GitHub si hay una versión nueva, como mucho una vez '
            'al día y sin enviar tus datos.',
          ),
          value: controlador.automatica,
          onChanged: controlador.cambiarAutomatica,
        ),
      ),
    );
  }
}
