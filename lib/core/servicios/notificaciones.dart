import 'package:flutter/foundation.dart';

import '../models/aviso.dart';

enum EstadoPermisoNotificaciones {
  concedido,
  denegado,
  bloqueado,
  noSoportado,
  desconocido,
}

abstract class NotificacionesAvisos {
  Future<void> inicializar();

  Future<EstadoPermisoNotificaciones> estadoPermiso();

  Future<EstadoPermisoNotificaciones> solicitarPermiso();

  Future<void> mostrar(AvisoAfectado aviso);

  Future<void> cancelarTodas();

  ValueListenable<String?> get avisoPendiente;

  void limpiarAvisoPendiente();

  void dispose();
}

class NotificacionesAvisosNulo implements NotificacionesAvisos {
  final ValueNotifier<String?> _pendiente = ValueNotifier(null);

  @override
  ValueListenable<String?> get avisoPendiente => _pendiente;

  @override
  Future<void> inicializar() async {}

  @override
  Future<EstadoPermisoNotificaciones> estadoPermiso() async =>
      EstadoPermisoNotificaciones.noSoportado;

  @override
  Future<EstadoPermisoNotificaciones> solicitarPermiso() async =>
      EstadoPermisoNotificaciones.noSoportado;

  @override
  Future<void> mostrar(AvisoAfectado aviso) async {}

  @override
  Future<void> cancelarTodas() async {}

  @override
  void limpiarAvisoPendiente() => _pendiente.value = null;

  @override
  void dispose() => _pendiente.dispose();
}
