import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/utilidades/formato.dart';
import '../actualizaciones_controller.dart';

Future<void> iniciarActualizacion(BuildContext context) async {
  final controlador = context.read<ActualizacionesController>();
  if (controlador.instalaEnApp) {
    unawaited(controlador.actualizar());
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ChangeNotifierProvider.value(
        value: controlador,
        child: const DialogoDescarga(),
      ),
    );
    return;
  }
  final pagina = controlador.disponible?.pagina;
  if (pagina == null || await controlador.abrirDescarga()) return;
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('No se pudo abrir el navegador'),
      content: SelectableText(
        'Copia esta dirección para descargarla:\n$pagina',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );
}

class DialogoDescarga extends StatefulWidget {
  const DialogoDescarga({super.key});

  @override
  State<DialogoDescarga> createState() => _DialogoDescargaState();
}

class _DialogoDescargaState extends State<DialogoDescarga> {
  late final ActualizacionesController _controlador;
  bool _cancelando = false;

  @override
  void initState() {
    super.initState();
    _controlador = context.read<ActualizacionesController>();
    _controlador.addListener(_alCambiar);
  }

  @override
  void dispose() {
    _controlador.removeListener(_alCambiar);
    super.dispose();
  }

  void _alCambiar() {
    if (_cancelando && _controlador.fase == FaseDescarga.inactiva) {
      Navigator.of(context).pop();
    } else if (_controlador.fase != FaseDescarga.descargando) {
      _cancelando = false;
    }
  }

  void _cancelar() {
    setState(() => _cancelando = true);
    _controlador.cancelarDescarga();
  }

  void _cerrar() {
    _controlador.cerrarDescarga();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<ActualizacionesController>();
    final descargando =
        controlador.fase == FaseDescarga.descargando ||
        controlador.fase == FaseDescarga.inactiva;
    return PopScope(
      canPop: !descargando,
      child: AlertDialog(
        title: const Text('Actualizar TolochaMeteo'),
        content: switch (controlador.fase) {
          FaseDescarga.permiso => const Text(
            'Android necesita tu permiso para que TolochaMeteo instale sus '
            'actualizaciones. Actívalo en los ajustes, vuelve y pulsa '
            'Continuar.',
          ),
          FaseDescarga.instalador => const Text(
            'Descarga verificada. Confirma la instalación en la ventana de '
            'Android. Tus favoritos y ajustes se conservan.',
          ),
          FaseDescarga.error => Text(controlador.errorDescarga ?? ''),
          FaseDescarga.descargando ||
          FaseDescarga.inactiva => _Progreso(controlador: controlador),
        },
        actions: [
          if (descargando)
            TextButton(
              onPressed: _cancelando ? null : _cancelar,
              child: Text(_cancelando ? 'Cancelando…' : 'Cancelar'),
            )
          else
            TextButton(onPressed: _cerrar, child: const Text('Cerrar')),
          if (controlador.fase == FaseDescarga.permiso) ...[
            TextButton(
              onPressed: controlador.pedirPermiso,
              child: const Text('Abrir ajustes'),
            ),
            FilledButton(
              onPressed: controlador.actualizar,
              child: const Text('Continuar'),
            ),
          ],
          if (controlador.fase == FaseDescarga.instalador)
            FilledButton(
              onPressed: controlador.reabrirInstalador,
              child: const Text('Volver a abrir'),
            ),
          if (controlador.fase == FaseDescarga.error)
            FilledButton(
              onPressed: controlador.actualizar,
              child: const Text('Reintentar'),
            ),
        ],
      ),
    );
  }
}

class _Progreso extends StatelessWidget {
  const _Progreso({required this.controlador});

  final ActualizacionesController controlador;

  @override
  Widget build(BuildContext context) {
    final preparado = controlador.recibidos > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: preparado ? controlador.porcentaje / 100 : null,
        ),
        const SizedBox(height: 12),
        Text(
          preparado
              ? 'Descargando ${controlador.porcentaje} % de '
                    '${formatearTamano(controlador.total)}'
              : 'Preparando la descarga…',
        ),
      ],
    );
  }
}
