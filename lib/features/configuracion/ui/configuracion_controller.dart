import 'package:material_ui/material_ui.dart';

import '../../../core/api/aemet_cliente.dart';
import '../../../core/api/aemet_error.dart';
import '../data/configuracion_repositorio.dart';

class ConfiguracionController extends ChangeNotifier {
  ConfiguracionController({
    required ConfiguracionRepositorio repositorio,
    required AemetCliente cliente,
    required String apiBaseDirecta,
    String servidorPorDefecto = '',
    String tokenPorDefecto = '',
  }) : _repositorio = repositorio,
       _cliente = cliente,
       _apiBaseDirecta = apiBaseDirecta,
       _servidorPorDefecto = _normalizarUrlPorDefecto(servidorPorDefecto),
       _tokenPorDefecto = tokenPorDefecto.trim();

  static const _mensajeFaltaToken =
      'Falta el token familiar. Pídelo a quien administra el servidor.';

  static String _normalizarUrlPorDefecto(String valor) =>
      valor.trim().replaceFirst(RegExp(r'/+$'), '');

  final ConfiguracionRepositorio _repositorio;
  final AemetCliente _cliente;
  final String _apiBaseDirecta;
  final String _servidorPorDefecto;
  final String _tokenPorDefecto;

  String _apiKey = '';
  ThemeMode _tema = ThemeMode.system;
  bool _usarServidor = false;
  String _servidorUrl = '';
  String _servidorToken = '';
  bool _cargada = false;
  bool _probando = false;
  bool _probandoServidor = false;
  String? _mensajePrueba;
  String? _mensajeServidor;
  bool _pruebaCorrecta = false;
  bool _servidorCorrecto = false;

  String get apiKey => _apiKey;
  ThemeMode get tema => _tema;
  bool get cargada => _cargada;
  bool get probando => _probando;
  bool get probandoServidor => _probandoServidor;
  String? get mensajePrueba => _mensajePrueba;
  String? get mensajeServidor => _mensajeServidor;
  bool get pruebaCorrecta => _pruebaCorrecta;
  bool get servidorCorrecto => _servidorCorrecto;
  bool get tieneApiKey => _apiKey.trim().isNotEmpty;
  bool get usarServidor => _usarServidor;
  String get servidorUrl => _servidorUrl;
  String get servidorToken => _servidorToken;
  String get servidorPorDefecto => _servidorPorDefecto;
  bool get esServidorMismoOrigen =>
      _usarServidor && _servidorUrl.trim().isEmpty;
  bool get servidorRelativoPorDefecto => !Uri.parse(_apiBaseDirecta).hasScheme;
  bool get faltaTokenServidor => _usarServidor && _servidorToken.trim().isEmpty;
  bool get servidorDisponible =>
      _usarServidor && (!faltaTokenServidor || servidorRelativoPorDefecto);
  bool get puedeConsultarEstaciones => servidorDisponible || tieneApiKey;

  Future<void> cargar() async {
    final resultados = await Future.wait<Object?>([
      _repositorio.leerApiKey(),
      _repositorio.leerTema(),
      _repositorio.leerServidor(),
    ]);
    _apiKey = resultados[0] as String;
    _tema = resultados[1] as ThemeMode;
    final servidor = resultados[2] as ConfiguracionServidor?;

    if (servidor != null) {
      _usarServidor = servidor.activo;
      _servidorUrl = servidor.url;
      _servidorToken = servidor.token.isNotEmpty
          ? servidor.token
          : _tokenPorDefecto;
    } else {
      _usarServidor =
          _servidorPorDefecto.isNotEmpty || servidorRelativoPorDefecto;
      // En la web servida por el mismo dominio conviene usar rutas relativas;
      // en las apps nativas se usa la URL absoluta por defecto.
      _servidorUrl = servidorRelativoPorDefecto ? '' : _servidorPorDefecto;
      _servidorToken = _tokenPorDefecto;
    }

    _aplicarClientes();
    _cargada = true;
    notifyListeners();
  }

  void _aplicarClientes() {
    if (servidorDisponible) {
      final servidor = _servidorUrl.trim().replaceFirst(RegExp(r'/+$'), '');
      if (servidor.isEmpty) {
        _cliente.baseUrl = _apiBaseDirecta;
        _cliente.baseUrlDatos = _apiBaseDirecta.endsWith('-api')
            ? '${_apiBaseDirecta.substring(0, _apiBaseDirecta.length - 4)}-sh'
            : _apiBaseDirecta;
      } else {
        _cliente.baseUrl = '$servidor/aemet-api';
        _cliente.baseUrlDatos = '$servidor/aemet-sh';
      }
      _cliente.token = _servidorToken.trim();
      _cliente.claveEnServidor = true;
      _cliente.apiKey = '';
    } else {
      _cliente.baseUrl = _apiBaseDirecta;
      _cliente.baseUrlDatos = '';
      _cliente.token = '';
      _cliente.claveEnServidor = false;
      _cliente.apiKey = _apiKey;
    }
  }

  Future<void> guardarApiKey(String valor) async {
    _apiKey = valor.trim();
    _mensajePrueba = null;
    _pruebaCorrecta = false;
    await _repositorio.guardarApiKey(_apiKey);
    _aplicarClientes();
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

  String? _normalizarUrl(String valor) {
    final texto = valor.trim().replaceFirst(RegExp(r'/+$'), '');
    if (texto.isEmpty) return '';
    final uri = Uri.tryParse(texto);
    final esLocal =
        uri?.host == 'localhost' ||
        uri?.host == '127.0.0.1' ||
        uri?.host == '::1';
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && !(uri.scheme == 'http' && esLocal))) {
      return null;
    }
    return texto;
  }

  Future<bool> guardarServidor({
    required bool activo,
    required String url,
    required String token,
  }) async {
    final normalizada = _normalizarUrl(url);
    if (normalizada == null) {
      _mensajeServidor = 'La URL del servidor debe usar HTTPS. Ejemplo: https://meteo.jlizquierdo.com.';
      _servidorCorrecto = false;
      notifyListeners();
      return false;
    }
    if (activo && normalizada.isEmpty && Uri.parse(_apiBaseDirecta).hasScheme) {
      _mensajeServidor = 'Escribe la URL del servidor (por ejemplo, https://meteo.jlizquierdo.com).';
      _servidorCorrecto = false;
      notifyListeners();
      return false;
    }
    if (activo && token.trim().isEmpty) {
      _mensajeServidor = _mensajeFaltaToken;
      _servidorCorrecto = false;
      notifyListeners();
      return false;
    }
    if (activo && token.trim().length < 16) {
      _mensajeServidor = 'El token debe tener al menos 16 caracteres. Usa uno largo y aleatorio.';
      _servidorCorrecto = false;
      notifyListeners();
      return false;
    }

    _usarServidor = activo;
    _servidorUrl = normalizada;
    _servidorToken = token.trim();
    _mensajeServidor = null;
    _servidorCorrecto = false;
    await _repositorio.guardarServidor(
      ConfiguracionServidor(
        activo: _usarServidor,
        url: _servidorUrl,
        token: _servidorToken,
      ),
    );
    _aplicarClientes();
    notifyListeners();
    return true;
  }

  Future<bool> probarServidor() async {
    if (!_usarServidor) {
      _mensajeServidor = 'Activa primero el modo servidor.';
      _servidorCorrecto = false;
      notifyListeners();
      return false;
    }
    if (faltaTokenServidor) {
      _mensajeServidor = _mensajeFaltaToken;
      _servidorCorrecto = false;
      notifyListeners();
      return false;
    }
    if (_servidorToken.trim().length < 16) {
      _mensajeServidor = 'El token del servidor es demasiado corto.';
      _servidorCorrecto = false;
      notifyListeners();
      return false;
    }
    _probandoServidor = true;
    _mensajeServidor = null;
    notifyListeners();
    _aplicarClientes();
    try {
      await _cliente.probarClave();
      _mensajeServidor =
          'El servidor y la clave de AEMET funcionan correctamente.';
      _servidorCorrecto = true;
      return true;
    } on AemetError catch (error) {
      _mensajeServidor = error.mensaje;
      _servidorCorrecto = false;
      return false;
    } finally {
      _probandoServidor = false;
      notifyListeners();
    }
  }

  Future<void> cambiarTema(ThemeMode tema) async {
    _tema = tema;
    notifyListeners();
    await _repositorio.guardarTema(tema);
  }
}
