import 'package:flutter/foundation.dart';

import '../../../core/api/aemet_error.dart';
import '../../../core/models/favorito.dart';
import '../../../core/models/observacion.dart';
import '../../../core/models/prevision.dart';
import '../../../core/repositorios/observacion_repositorio.dart';
import '../../../core/repositorios/prevision_repositorio.dart';
import '../../../core/utilidades/hora_oficial.dart';
import '../../configuracion/ui/configuracion_controller.dart';
import '../../favoritos/ui/favoritos_controller.dart';

class InicioController extends ChangeNotifier {
  InicioController({
    required FavoritosController favoritos,
    required PrevisionRepositorio prevision,
    required ObservacionRepositorio observacion,
    required ConfiguracionController configuracion,
    DateTime Function()? reloj,
  }) : _favoritos = favoritos,
       _prevision = prevision,
       _observacion = observacion,
       _configuracion = configuracion,
       _reloj = reloj ?? DateTime.now {
    _favoritos.addListener(_alCambiarFavoritos);
    _configuracion.addListener(_alCambiarConfiguracion);
  }

  static const _maximo = 6;

  final FavoritosController _favoritos;
  final PrevisionRepositorio _prevision;
  final ObservacionRepositorio _observacion;
  final ConfiguracionController _configuracion;
  final DateTime Function() _reloj;

  final Map<String, PrevisionMunicipio> _resumenesMunicipios = {};
  final Map<String, Observacion> _resumenesEstaciones = {};
  final Map<String, String> _errores = {};
  PrevisionMunicipio? _previsionAhora;
  String? _idPrevisionAhora;
  _SolicitudAhora? _consultaAhoraEnCurso;
  bool _cargando = false;
  bool _sinClave = false;
  bool _cargandoAhora = false;
  String? _errorAhora;
  int _generacion = 0;
  int _generacionAhora = 0;

  Map<String, PrevisionMunicipio> get resumenesMunicipios =>
      Map.unmodifiable(_resumenesMunicipios);
  Map<String, Observacion> get resumenesEstaciones =>
      Map.unmodifiable(_resumenesEstaciones);
  Map<String, String> get errores => Map.unmodifiable(_errores);
  bool get cargando => _cargando;
  bool get sinClave => _sinClave;
  Favorito? get municipioPrincipal => _favoritos.municipioPrincipal;
  PrevisionMunicipio? get previsionAhora {
    final principal = _favoritos.municipioPrincipal;
    if (principal == null || _idPrevisionAhora != principal.id) return null;
    return _previsionAhora;
  }

  HoraPrevision? get horaAhora {
    final principal = _favoritos.municipioPrincipal;
    final prevision = previsionAhora;
    if (principal == null || prevision == null) return null;
    return seleccionarHoraActual(prevision.horas, _reloj(), principal.id);
  }

  bool get cargandoAhora => _cargandoAhora;
  String? get errorAhora {
    final principal = _favoritos.municipioPrincipal;
    if (principal == null || _idPrevisionAhora != principal.id) return null;
    return _errorAhora;
  }

  String _firmaConfiguracion() =>
      '${_configuracion.apiKey}|${_configuracion.tieneApiKey}|'
      '${_configuracion.usarServidor}|${_configuracion.servidorUrl}|'
      '${_configuracion.servidorToken}';

  void _alCambiarFavoritos() {
    cargar();
  }

  void _alCambiarConfiguracion() {
    final firma = _firmaConfiguracion();
    if (firma != _ultimaFirmaConfiguracion) {
      _ultimaFirmaConfiguracion = firma;
      cargar();
    }
  }

  String? _ultimaFirmaConfiguracion;

  Future<void> cargar({bool forzarAhora = false}) async {
    final generacion = ++_generacion;
    _cargando = true;
    _sinClave = false;
    _errores.clear();
    final principal = _favoritos.municipioPrincipal;
    final solicitudAhora = _prepararAhora(principal, forzar: forzarAhora);
    notifyListeners();

    final municipios = _favoritos.municipios.take(_maximo).toList();
    final estaciones = _favoritos.estaciones.take(_maximo).toList();

    await Future.wait([
      for (final favorito in municipios) _cargarMunicipio(favorito, generacion),
      for (final favorito in estaciones) _cargarEstacion(favorito, generacion),
    ]);

    if (generacion == _generacion) {
      _cargando = false;
      notifyListeners();
    }

    if (solicitudAhora != null) {
      await solicitudAhora.tarea;
    }
  }

  Future<void> actualizarAhora() async {
    final principal = _favoritos.municipioPrincipal;
    final solicitud = _prepararAhora(principal);
    notifyListeners();
    if (solicitud == null) return;
    await solicitud.tarea;
  }

  _SolicitudAhora? _prepararAhora(Favorito? principal, {bool forzar = false}) {
    final firma = _firmaConfiguracion();
    if (principal == null) {
      _generacionAhora++;
      _consultaAhoraEnCurso = null;
      _cargandoAhora = false;
      _errorAhora = null;
      _previsionAhora = null;
      _idPrevisionAhora = null;
      return null;
    }
    final enCurso = _consultaAhoraEnCurso;
    if (!forzar &&
        enCurso != null &&
        enCurso.idMunicipio == principal.id &&
        enCurso.firmaConfiguracion == firma &&
        enCurso.generacion == _generacionAhora) {
      _errorAhora = null;
      _cargandoAhora = true;
      return enCurso;
    }
    final generacion = ++_generacionAhora;
    _errorAhora = null;
    if (_idPrevisionAhora != principal.id) {
      _previsionAhora = null;
    }
    _idPrevisionAhora = principal.id;
    _cargandoAhora = true;
    final solicitud = _SolicitudAhora(
      idMunicipio: principal.id,
      firmaConfiguracion: firma,
      generacion: generacion,
    );
    _consultaAhoraEnCurso = solicitud;
    solicitud.tarea = _ejecutarSolicitudAhora(principal, solicitud);
    return solicitud;
  }

  Future<void> _ejecutarSolicitudAhora(
    Favorito principal,
    _SolicitudAhora solicitud,
  ) async {
    try {
      final prevision = await _prevision.horaria(principal.aMunicipio());
      if (solicitud.generacion != _generacionAhora) return;
      _previsionAhora = prevision;
      _idPrevisionAhora = principal.id;
      _errorAhora = null;
    } on AemetError catch (error) {
      if (solicitud.generacion != _generacionAhora) return;
      _errorAhora = error.mensaje;
    } catch (_) {
      if (solicitud.generacion != _generacionAhora) return;
      _errorAhora =
          'No se ha podido consultar la previsión de esta hora. '
          'Inténtalo de nuevo más tarde.';
    } finally {
      if (solicitud.generacion == _generacionAhora) {
        _cargandoAhora = false;
        if (identical(_consultaAhoraEnCurso, solicitud)) {
          _consultaAhoraEnCurso = null;
        }
        notifyListeners();
      }
    }
  }

  Future<void> _cargarMunicipio(Favorito favorito, int generacion) async {
    try {
      final prevision = await _prevision.diaria(favorito.aMunicipio());
      if (generacion != _generacion) return;
      _resumenesMunicipios[favorito.clave] = prevision;
    } on AemetError catch (error) {
      if (generacion != _generacion) return;
      _errores[favorito.clave] = error.mensaje;
    }
  }

  Future<void> _cargarEstacion(Favorito favorito, int generacion) async {
    if (!_configuracion.puedeConsultarEstaciones) {
      _sinClave = true;
      return;
    }
    try {
      final observaciones = await _observacion.estacion(favorito.id);
      if (generacion != _generacion) return;
      if (observaciones.isNotEmpty) {
        _resumenesEstaciones[favorito.clave] = observaciones.last;
      }
    } on AemetError catch (error) {
      if (generacion != _generacion) return;
      _errores[favorito.clave] = error.mensaje;
    }
  }

  Future<void> recargar() async {
    _prevision.limpiarCache();
    _observacion.limpiarCache();
    await cargar(forzarAhora: true);
  }

  @override
  void dispose() {
    _favoritos.removeListener(_alCambiarFavoritos);
    _configuracion.removeListener(_alCambiarConfiguracion);
    super.dispose();
  }
}

class _SolicitudAhora {
  _SolicitudAhora({
    required this.idMunicipio,
    required this.firmaConfiguracion,
    required this.generacion,
  });

  final String idMunicipio;
  final String firmaConfiguracion;
  final int generacion;
  late Future<void> tarea;
}
