import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/utilidades/formato.dart';
import '../actualizaciones_controller.dart';
import 'aviso_actualizacion.dart';
import 'dialogo_descarga.dart';

class ComprobarActualizaciones extends StatelessWidget {
  const ComprobarActualizaciones({super.key});

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<ActualizacionesController>();
    if (!controlador.soportado) return const SizedBox.shrink();
    final tema = Theme.of(context);
    final release = controlador.disponible;
    final apk = controlador.instalaEnApp ? release?.apk : null;
    final mensaje = controlador.mensajeManual;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          if (release != null) ...[
            Text(
              'Versión ${release.version} disponible'
              '${apk == null ? '' : ' (${formatearTamano(apk.tamanoBytes)})'}',
              textAlign: TextAlign.center,
              style: tema.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => iniciarActualizacion(context),
              icon: const Icon(Icons.system_update_alt),
              label: Text(textoAccionActualizacion(controlador)),
            ),
            const SizedBox(height: 4),
          ],
          OutlinedButton.icon(
            onPressed: controlador.comprobandoManual
                ? null
                : controlador.comprobarManual,
            icon: controlador.comprobandoManual
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            label: Text(
              controlador.comprobandoManual
                  ? 'Comprobando…'
                  : 'Comprobar actualizaciones',
            ),
          ),
          if (mensaje != null) ...[
            const SizedBox(height: 8),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall?.copyWith(
                color: controlador.falloManual ? tema.colorScheme.error : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
