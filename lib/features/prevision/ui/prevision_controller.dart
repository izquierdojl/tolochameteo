import 'package:flutter/foundation.dart';

import '../../../core/api/aemet_error.dart';
import '../../../core/models/municipio.dart';
import '../../../core/models/prevision.dart';
import '../../../core/repositorios/prevision_repositorio.dart';

class PrevisionController extends ChangeNotifier {
  PrevisionController({required PrevisionRepositorio repositorio})
    : _repositorio = repositorio;

  final PrevisionRepositorio _repositorio;

  Municipio? _municipio;
  PrevisionMunicipio? _diaria;
  PrevisionMunicipio? _horaria;
  bool _cargandoDiaria = false;
  bool _cargandoHoraria = false;
  String? _errorDiaria;
  String? _errorHoraria;
  int _pestana = 0;

  Municipio? get municipio => _municipio;
  PrevisionMunicipio? get diaria => _diaria;
  PrevisionMunicipio? get horaria => _horaria;
  bool get cargandoDiaria => _cargandoDiaria;
  bool get cargandoHoraria => _cargandoHoraria;
  bool get cargando => _cargandoDiaria || _cargandoHoraria;
  String? get errorDiaria => _errorDiaria;
  String? get errorHoraria => _errorHoraria;
  int get pestana => _pestana;

  void cambiarPestana(int indice) {
    if (_pestana == indice) return;
    _pestana = indice;
    notifyListeners();
  }

  Future<void> seleccionar(
    Municipio municipio, {
    bool cargarAhora = true,
  }) async {
    if (_municipio?.id == municipio.id &&
        (_diaria != null || _horaria != null)) {
      return;
    }
    _municipio = municipio;
    _diaria = null;
    _horaria = null;
    _errorDiaria = null;
    _errorHoraria = null;
    notifyListeners();
    if (cargarAhora) await cargar();
  }

  Future<void> cargar() async {
    final municipio = _municipio;
    if (municipio == null) return;
    _cargandoDiaria = true;
    _cargandoHoraria = true;
    _errorDiaria = null;
    _errorHoraria = null;
    notifyListeners();

    await Future.wait([_cargarDiaria(municipio), _cargarHoraria(municipio)]);
  }

  Future<void> _cargarDiaria(Municipio municipio) async {
    try {
      final datos = await _repositorio.diaria(municipio);
      if (_municipio?.id == municipio.id) _diaria = datos;
    } on AemetError catch (error) {
      if (_municipio?.id == municipio.id) _errorDiaria = error.mensaje;
    } finally {
      if (_municipio?.id == municipio.id) _cargandoDiaria = false;
      notifyListeners();
    }
  }

  Future<void> _cargarHoraria(Municipio municipio) async {
    try {
      final datos = await _repositorio.horaria(municipio);
      if (_municipio?.id == municipio.id) _horaria = datos;
    } on AemetError catch (error) {
      if (_municipio?.id == municipio.id) _errorHoraria = error.mensaje;
    } finally {
      if (_municipio?.id == municipio.id) _cargandoHoraria = false;
      notifyListeners();
    }
  }

  Future<void> recargar() async {
    _repositorio.limpiarCache();
    await cargar();
  }
}
