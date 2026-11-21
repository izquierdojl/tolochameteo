import 'package:flutter/foundation.dart';

import '../../../core/api/aemet_error.dart';
import '../../../core/models/favorito.dart';
import '../../../core/models/observacion.dart';
import '../../../core/models/prevision.dart';
import '../../../core/repositorios/observacion_repositorio.dart';
import '../../../core/repositorios/prevision_repositorio.dart';
import '../../configuracion/ui/configuracion_controller.dart';
import '../../favoritos/ui/favoritos_controller.dart';

class InicioController extends ChangeNotifier {
  InicioController({
    required FavoritosController favoritos,
    required PrevisionRepositorio prevision,
    required ObservacionRepositorio observacion,
    required ConfiguracionController configuracion,
  }) : _favoritos = favoritos,
       _prevision = prevision,
       _observacion = observacion,
       _configuracion = configuracion {
    _favoritos.addListener(_alCambiarFavoritos);
    _configuracion.addListener(_alCambiarConfiguracion);
  }

  static const _maximo = 6;

  final FavoritosController _favoritos;
  final PrevisionRepositorio _prevision;
  final ObservacionRepositorio _observacion;
  final ConfiguracionController _configuracion;

  final Map<String, PrevisionMunicipio> _resumenesMunicipios = {};
  final Map<String, Observacion> _resumenesEstaciones = {};
  final Map<String, String> _errores = {};
  bool _cargando = false;
  bool _sinClave = false;
  int _generacion = 0;

  Map<String, PrevisionMunicipio> get resumenesMunicipios =>
      Map.unmodifiable(_resumenesMunicipios);
  Map<String, Observacion> get resumenesEstaciones =>
      Map.unmodifiable(_resumenesEstaciones);
  Map<String, String> get errores => Map.unmodifiable(_errores);
  bool get cargando => _cargando;
  bool get sinClave => _sinClave;

  void _alCambiarFavoritos() {
    cargar();
  }

  void _alCambiarConfiguracion() {
    final firma =
        '${_configuracion.tieneApiKey}|${_configuracion.usarServidor}|'
        '${_configuracion.servidorUrl}|${_configuracion.servidorToken}';
    if (firma != _ultimaFirmaConfiguracion) {
      _ultimaFirmaConfiguracion = firma;
      cargar();
    }
  }

  String? _ultimaFirmaConfiguracion;

  Future<void> cargar() async {
    final generacion = ++_generacion;
    _cargando = true;
    _sinClave = false;
    _errores.clear();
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
    if (!_configuracion.tieneApiKey && !_configuracion.usarServidor) {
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
    await cargar();
  }

  @override
  void dispose() {
    _favoritos.removeListener(_alCambiarFavoritos);
    _configuracion.removeListener(_alCambiarConfiguracion);
    super.dispose();
  }
}
