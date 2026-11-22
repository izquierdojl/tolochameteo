import 'package:flutter/foundation.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/core/servicios/notificaciones.dart';
import 'package:tolochameteo/features/avisos/data/segundo_plano.dart';

class NotificacionesFake implements NotificacionesAvisos {
  final ValueNotifier<String?> _pendiente = ValueNotifier(null);
  final List<AvisoAfectado> mostradas = [];
  EstadoPermisoNotificaciones permiso = EstadoPermisoNotificaciones.concedido;
  EstadoPermisoNotificaciones permisoAlSolicitar =
      EstadoPermisoNotificaciones.concedido;
  bool canceladas = false;
  bool inicializada = false;
  bool eliminada = false;
  bool _disposed = false;

  @override
  ValueListenable<String?> get avisoPendiente => _pendiente;

  @override
  Future<void> inicializar() async {
    inicializada = true;
  }

  @override
  Future<EstadoPermisoNotificaciones> estadoPermiso() async => permiso;

  @override
  Future<EstadoPermisoNotificaciones> solicitarPermiso() async {
    permiso = permisoAlSolicitar;
    return permiso;
  }

  @override
  Future<void> mostrar(AvisoAfectado aviso) async {
    mostradas.add(aviso);
  }

  @override
  Future<void> cancelarTodas() async {
    canceladas = true;
  }

  @override
  void limpiarAvisoPendiente() => _pendiente.value = null;

  @override
  void dispose() {
    eliminada = true;
    if (_disposed) return;
    _disposed = true;
    _pendiente.dispose();
  }
}

class SegundoPlanoFake implements ServicioSegundoPlano {
  SegundoPlanoFake({this.habilitado = true});

  final bool habilitado;
  bool activo = false;
  int activaciones = 0;
  int desactivaciones = 0;

  @override
  bool get soportado => habilitado;

  @override
  Future<void> activar() async {
    activo = true;
    activaciones++;
  }

  @override
  Future<void> desactivar() async {
    activo = false;
    desactivaciones++;
  }
}
