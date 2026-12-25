import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/utilidades/formato.dart';
import '../actualizaciones_controller.dart';
import 'dialogo_descarga.dart';

class AvisoActualizacion extends StatelessWidget {
  const AvisoActualizacion({super.key});

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<ActualizacionesController>();
    final release = controlador.disponible;
    if (release == null || !controlador.avisoVisible) {
      return const SizedBox.shrink();
    }
    final tema = Theme.of(context);
    final color = tema.colorScheme.onSecondaryContainer;
    final apk = controlador.instalaEnApp ? release.apk : null;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      color: tema.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.system_update_alt, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Hay una versión nueva: ${release.version}'
                    '${apk == null ? '' : ' (${formatearTamano(apk.tamanoBytes)})'}',
                    style: tema.textTheme.titleSmall?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () => iniciarActualizacion(context),
                  child: Text(textoAccionActualizacion(controlador)),
                ),
                TextButton(
                  onPressed: controlador.ocultarAviso,
                  child: const Text('Ahora no'),
                ),
                TextButton(
                  onPressed: controlador.descartarVersion,
                  child: const Text('No avisar de esta versión'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String textoAccionActualizacion(ActualizacionesController controlador) =>
    controlador.instalaEnApp ? 'Actualizar' : 'Ver descarga';
