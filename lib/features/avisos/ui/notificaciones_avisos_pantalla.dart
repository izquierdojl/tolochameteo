import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/models/aviso.dart';
import '../../../core/servicios/notificaciones.dart';
import 'avisos_controller.dart';
import 'notificaciones_avisos_controller.dart';

class NotificacionesAvisosPantalla extends StatelessWidget {
  const NotificacionesAvisosPantalla({super.key});

  String _textoPermiso(EstadoPermisoNotificaciones permiso) =>
      switch (permiso) {
        EstadoPermisoNotificaciones.concedido => 'Permiso concedido',
        EstadoPermisoNotificaciones.denegado =>
          'Permiso denegado. Actívalo en los ajustes del sistema.',
        EstadoPermisoNotificaciones.bloqueado =>
          'Notificaciones bloqueadas por el sistema.',
        EstadoPermisoNotificaciones.noSoportado =>
          'Este dispositivo no admite notificaciones de la app.',
        EstadoPermisoNotificaciones.desconocido =>
          'Todavía no se ha solicitado el permiso.',
      };

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<NotificacionesAvisosController>();
    final tema = Theme.of(context);
    final permisoConcedido =
        controlador.permiso == EstadoPermisoNotificaciones.concedido;

    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones de avisos')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Notificaciones del sistema'),
                  subtitle: const Text(
                    'Avisa cuando aparezca un aviso nuevo o suba de nivel.',
                  ),
                  value: controlador.notificacionesActivas,
                  onChanged: (valor) async {
                    final correcto = await controlador.activarNotificaciones(
                      valor,
                    );
                    if (correcto && valor && context.mounted) {
                      await context.read<AvisosController>().cargar();
                    } else if (!correcto && valor && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No se concedió el permiso de notificaciones.',
                          ),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    permisoConcedido
                        ? Icons.check_circle_outline
                        : Icons.info_outline,
                    color: permisoConcedido
                        ? tema.colorScheme.primary
                        : tema.colorScheme.onSurfaceVariant,
                  ),
                  title: Text(_textoPermiso(controlador.permiso)),
                  trailing: TextButton(
                    onPressed: controlador.actualizarPermiso,
                    child: const Text('Comprobar'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nivel mínimo',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Los avisos por debajo de este nivel se ven en la app, '
                    'pero no generan notificación.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<NivelAviso>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: NivelAviso.amarillo,
                        label: Text('Amarillo'),
                      ),
                      ButtonSegment(
                        value: NivelAviso.naranja,
                        label: Text('Naranja'),
                      ),
                      ButtonSegment(
                        value: NivelAviso.rojo,
                        label: Text('Rojo'),
                      ),
                    ],
                    selected: {controlador.nivelMinimo},
                    onSelectionChanged: (seleccion) =>
                        controlador.cambiarNivelMinimo(seleccion.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Incluir avisos cercanos'),
                  subtitle: const Text(
                    'También notifica avisos fuera de la zona del favorito '
                    'pero dentro del radio configurado.',
                  ),
                  value: controlador.notificarCercanos,
                  onChanged: controlador.cambiarNotificarCercanos,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Comprobar en segundo plano'),
                  subtitle: Text(
                    controlador.segundoPlanoSoportado
                        ? 'Android comprueba cada unos 30 minutos; iOS lo '
                              'decide el sistema. Puede retrasarse por batería.'
                        : 'En esta plataforma solo se comprueba al abrir, '
                              'volver a la app o refrescar.',
                  ),
                  value: controlador.segundoPlano,
                  onChanged: controlador.segundoPlanoSoportado
                      ? (valor) async {
                          final correcto = await controlador
                              .cambiarSegundoPlano(valor);
                          if (!correcto && valor && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Activa primero las notificaciones.',
                                ),
                              ),
                            );
                          }
                        }
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'La primera sincronización solo crea la línea base: no se '
            'notifican de golpe todos los avisos que ya existían. No se '
            'repite un aviso ni se notifican bajadas de nivel o prórrogas.',
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Las notificaciones pueden retrasarse. Esta app no sustituye a '
            'los canales oficiales de emergencia.',
            style: tema.textTheme.labelSmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
