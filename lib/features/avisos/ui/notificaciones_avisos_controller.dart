import 'package:flutter/foundation.dart';

import '../../../core/models/aviso.dart';
import '../../../core/models/preferencias_avisos.dart';
import '../../../core/servicios/notificaciones.dart';
import '../data/preferencias_avisos_repositorio.dart';
import '../data/segundo_plano.dart';

class NotificacionesAvisosController extends ChangeNotifier {
  NotificacionesAvisosController({
    required PreferenciasAvisosRepositorio preferencias,
    required NotificacionesAvisos notificaciones,
    required ServicioSegundoPlano segundoPlano,
  }) : _preferencias = preferencias,
       _notificaciones = notificaciones,
       _segundoPlano = segundoPlano;

  final PreferenciasAvisosRepositorio _preferencias;
  final NotificacionesAvisos _notificaciones;
  final ServicioSegundoPlano _segundoPlano;

  PreferenciasAvisos _prefs = PreferenciasAvisos.porDefecto();
  EstadoPermisoNotificaciones _permiso =
      EstadoPermisoNotificaciones.desconocido;
  bool _cargando = true;
  String? _error;

  PreferenciasAvisos get preferencias => _prefs;
  EstadoPermisoNotificaciones get permiso => _permiso;
  bool get cargando => _cargando;
  String? get error => _error;
  bool get notificacionesActivas => _prefs.notificacionesActivas;
  bool get soportado => _segundoPlano.soportado;
  bool get segundoPlanoSoportado => _segundoPlano.soportado;
  NivelAviso get nivelMinimo => _prefs.nivelMinimo;
  bool get notificarCercanos => _prefs.notificarCercanos;
  bool get segundoPlano => _prefs.segundoPlano;

  ValueListenable<String?> get avisoPendiente => _notificaciones.avisoPendiente;

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _prefs = await _preferencias.leer();
      _permiso = await _notificaciones.estadoPermiso();
      if (_prefs.segundoPlano && _prefs.notificacionesActivas) {
        await _segundoPlano.activar();
      } else {
        await _segundoPlano.desactivar();
      }
    } catch (_) {
      _error = 'No se han podido cargar las preferencias de notificaciones.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> activarNotificaciones(bool valor) async {
    if (valor) {
      _permiso = await _notificaciones.solicitarPermiso();
      if (_permiso != EstadoPermisoNotificaciones.concedido) {
        _prefs = _prefs.copyWith(notificacionesActivas: false);
        await _preferencias.guardar(_prefs);
        notifyListeners();
        return false;
      }
      _prefs = _prefs.copyWith(notificacionesActivas: true);
      await _preferencias.guardar(_prefs);
      notifyListeners();
      return true;
    }

    _prefs = _prefs.copyWith(notificacionesActivas: false, segundoPlano: false);
    await _preferencias.guardar(_prefs);
    await _notificaciones.cancelarTodas();
    await _segundoPlano.desactivar();
    notifyListeners();
    return true;
  }

  Future<void> cambiarNivelMinimo(NivelAviso nivel) async {
    _prefs = _prefs.copyWith(nivelMinimo: nivel);
    await _preferencias.guardar(_prefs);
    notifyListeners();
  }

  Future<void> cambiarNotificarCercanos(bool valor) async {
    _prefs = _prefs.copyWith(notificarCercanos: valor);
    await _preferencias.guardar(_prefs);
    notifyListeners();
  }

  Future<bool> cambiarSegundoPlano(bool valor) async {
    if (valor && !_segundoPlano.soportado) return false;
    if (valor && !_prefs.notificacionesActivas) return false;
    _prefs = _prefs.copyWith(segundoPlano: valor);
    await _preferencias.guardar(_prefs);
    if (valor) {
      await _segundoPlano.activar();
    } else {
      await _segundoPlano.desactivar();
    }
    notifyListeners();
    return true;
  }

  Future<void> actualizarPermiso() async {
    _permiso = await _notificaciones.estadoPermiso();
    notifyListeners();
  }

  void limpiarAvisoPendiente() => _notificaciones.limpiarAvisoPendiente();

  @override
  void dispose() {
    _notificaciones.dispose();
    super.dispose();
  }
}
