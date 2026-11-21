import 'package:flutter/foundation.dart';

import '../../../core/api/aemet_error.dart';
import '../../../core/models/estacion.dart';
import '../../../core/models/observacion.dart';
import '../../../core/models/resumen_diario.dart';
import '../../../core/repositorios/observacion_repositorio.dart';
import '../../../core/utilidades/climatologia.dart';

class ObservacionController extends ChangeNotifier {
  ObservacionController({required ObservacionRepositorio repositorio})
    : _repositorio = repositorio;

  final ObservacionRepositorio _repositorio;

  Estacion? _estacion;
  List<Observacion> _observaciones = [];
  List<ObservacionDiaria> _climatologia = [];
  ResumenDiarioEstacion? _resumenReciente;
  bool _cargando = false;
  String? _error;
  String? _errorResumen;

  Estacion? get estacion => _estacion;
  List<Observacion> get observaciones => List.unmodifiable(_observaciones);
  List<ObservacionDiaria> get climatologia => List.unmodifiable(_climatologia);
  List<ResumenDiarioDia> get diasRecientes => List.unmodifiable(
    filtrarDiasRecientes(_resumenReciente?.dias ?? const [], _climatologia),
  );
  DateTime? get elaboradoReciente => _resumenReciente?.elaborado;
  bool get cargando => _cargando;
  String? get error => _error;
  String? get errorResumen => _errorResumen;
  Observacion? get ultima =>
      _observaciones.isEmpty ? null : _observaciones.last;

  Future<void> seleccionar(Estacion estacion, {bool cargar = true}) async {
    if (_estacion?.id == estacion.id && _observaciones.isNotEmpty) return;
    _estacion = estacion;
    _observaciones = [];
    _climatologia = [];
    _resumenReciente = null;
    _error = null;
    _errorResumen = null;
    notifyListeners();
    if (cargar) await this.cargar();
  }

  Future<void> cargar() async {
    final estacion = _estacion;
    if (estacion == null) return;
    _cargando = true;
    _error = null;
    _errorResumen = null;
    notifyListeners();

    try {
      final observaciones = await _repositorio.estacion(estacion.id);
      if (_estacion?.id == estacion.id) _observaciones = observaciones;
    } on AemetError catch (error) {
      if (_estacion?.id == estacion.id) _error = error.mensaje;
    }

    await Future.wait([
      _cargarClimatologia(estacion.id),
      _cargarResumen(estacion.id),
    ]);

    if (_estacion?.id == estacion.id) {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> _cargarClimatologia(String idema) async {
    try {
      final climatologia = await _repositorio.climatologia(idema);
      if (_estacion?.id == idema) _climatologia = climatologia;
    } on AemetError catch (error) {
      if (_estacion?.id == idema) _error ??= error.mensaje;
    }
  }

  Future<void> _cargarResumen(String idema) async {
    try {
      final resumen = await _repositorio.resumenReciente(idema);
      if (_estacion?.id == idema) _resumenReciente = resumen;
    } on AemetError catch (error) {
      if (_estacion?.id == idema) _errorResumen = error.mensaje;
    }
  }

  Future<void> recargar() async {
    _repositorio.limpiarCache();
    await cargar();
  }
}
