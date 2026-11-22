import '../../../core/models/aviso.dart';
import '../../../core/servicios/notificaciones.dart';
import 'comprobador_notificaciones.dart';
import 'estado_notificaciones_repositorio.dart';
import 'preferencias_avisos_repositorio.dart';

class NotificadorAvisos {
  NotificadorAvisos({
    required PreferenciasAvisosRepositorio preferencias,
    required EstadoNotificacionesRepositorio estado,
    required NotificacionesAvisos notificaciones,
    ComprobadorNotificacionesAvisos comprobador =
        const ComprobadorNotificacionesAvisos(),
  }) : _preferencias = preferencias,
       _estado = estado,
       _notificaciones = notificaciones,
       _comprobador = comprobador;

  final PreferenciasAvisosRepositorio _preferencias;
  final EstadoNotificacionesRepositorio _estado;
  final NotificacionesAvisos _notificaciones;
  final ComprobadorNotificacionesAvisos _comprobador;

  Future<void> procesar(List<AvisoAfectado> avisos) async {
    final preferencias = await _preferencias.leer();
    if (!preferencias.notificacionesActivas) return;

    final permiso = await _notificaciones.estadoPermiso();
    if (permiso == EstadoPermisoNotificaciones.denegado ||
        permiso == EstadoPermisoNotificaciones.noSoportado) {
      return;
    }

    final estado = await _estado.leer();
    final resultado = _comprobador.evaluar(
      avisos: avisos,
      preferencias: preferencias,
      estado: estado,
    );

    for (final aviso in resultado.notificar) {
      await _notificaciones.mostrar(aviso);
    }
    await _estado.guardar(resultado.estado);
  }
}
