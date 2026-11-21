import 'package:material_ui/material_ui.dart';

import '../../../core/api/aemet_cliente.dart';
import '../../../core/api/aemet_error.dart';
import '../data/configuracion_repositorio.dart';

class ConfiguracionController extends ChangeNotifier {
  ConfiguracionController({
    required ConfiguracionRepositorio repositorio,
    required AemetCliente cliente,
  }) : _repositorio = repositorio,
       _cliente = cliente;

  final ConfiguracionRepositorio _repositorio;
  final AemetCliente _cliente;

  String _apiKey = '';
  ThemeMode _tema = ThemeMode.system;
  bool _cargada = false;
  bool _probando = false;
  String? _mensajePrueba;
  bool _pruebaCorrecta = false;

  String get apiKey => _apiKey;
  ThemeMode get tema => _tema;
  bool get cargada => _cargada;
  bool get probando => _probando;
  String? get mensajePrueba => _mensajePrueba;
  bool get pruebaCorrecta => _pruebaCorrecta;
  bool get tieneApiKey => _apiKey.trim().isNotEmpty;

  Future<void> cargar() async {
    final resultados = await Future.wait([
      _repositorio.leerApiKey(),
      _repositorio.leerTema(),
    ]);
    _apiKey = resultados[0] as String;
    _tema = resultados[1] as ThemeMode;
    _cliente.apiKey = _apiKey;
    _cargada = true;
    notifyListeners();
  }

  Future<void> guardarApiKey(String valor) async {
    _apiKey = valor.trim();
    _cliente.apiKey = _apiKey;
    _mensajePrueba = null;
    _pruebaCorrecta = false;
    await _repositorio.guardarApiKey(_apiKey);
    notifyListeners();
  }

  Future<bool> probarApiKey() async {
    if (_apiKey.trim().isEmpty) {
      _mensajePrueba = 'Escribe primero una clave de AEMET.';
      _pruebaCorrecta = false;
      notifyListeners();
      return false;
    }
    _probando = true;
    _mensajePrueba = null;
    notifyListeners();
    _cliente.apiKey = _apiKey;
    try {
      await _cliente.probarClave();
      _mensajePrueba = 'La clave funciona. AEMET ha respondido correctamente.';
      _pruebaCorrecta = true;
      return true;
    } on AemetError catch (error) {
      _mensajePrueba = error.mensaje;
      _pruebaCorrecta = false;
      return false;
    } finally {
      _probando = false;
      notifyListeners();
    }
  }

  Future<void> cambiarTema(ThemeMode tema) async {
    _tema = tema;
    notifyListeners();
    await _repositorio.guardarTema(tema);
  }
}
