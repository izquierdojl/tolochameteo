import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api/aemet_error.dart';
import '../api/codificacion.dart';
import '../utilidades/cache.dart';

class LimitesRadar {
  const LimitesRadar({
    required this.sur,
    required this.norte,
    required this.oeste,
    required this.este,
  });

  final double sur;
  final double norte;
  final double oeste;
  final double este;
}

class MarcoRainViewer {
  const MarcoRainViewer({
    required this.fecha,
    required this.host,
    required this.path,
  });

  final DateTime fecha;
  final String host;
  final String path;

  String get plantilla => '$host$path/256/{z}/{x}/{y}/2/1_1.png';
}

class MarcoAemet {
  const MarcoAemet({
    required this.fecha,
    required this.fichero,
    required this.baseUrl,
  });

  final DateTime fecha;
  final String fichero;
  final String baseUrl;

  String get url {
    final texto = '$baseUrl/radar/imagen-radar/compo/$fichero';
    final uri = Uri.parse(texto);
    return uri.hasScheme ? texto : Uri.base.resolve(texto).toString();
  }
}

class RainViewerCliente {
  RainViewerCliente({http.Client? clienteHttp})
    : _http = clienteHttp ?? http.Client();

  final http.Client _http;
  final CacheTemporal<List<MarcoRainViewer>> _cache = CacheTemporal(
    duracion: const Duration(minutes: 5),
  );

  Future<List<MarcoRainViewer>> marcos() async {
    final guardados = _cache.obtener('marcos');
    if (guardados != null) return guardados;

    try {
      final respuesta = await _http
          .get(Uri.parse('https://api.rainviewer.com/public/weather-maps.json'))
          .timeout(const Duration(seconds: 20));
      if (respuesta.statusCode != 200) {
        throw AemetError(
          TipoErrorAemet.red,
          'RainViewer respondió con ${respuesta.statusCode}.',
        );
      }
      final datos = jsonDecode(
        decodificarBytes(respuesta.bodyBytes),
      ) as Map<String, dynamic>;
      final host = datos['host']?.toString() ?? '';
      final radar = datos['radar'] as Map<String, dynamic>? ?? const {};
      final pasados = radar['past'] as List<dynamic>? ?? const [];
      final marcos = <MarcoRainViewer>[];
      for (final elemento in pasados) {
        final mapa = elemento as Map<String, dynamic>;
        final tiempo = mapa['time'];
        final path = mapa['path']?.toString();
        if (tiempo is! num || path == null) continue;
        marcos.add(
          MarcoRainViewer(
            fecha: DateTime.fromMillisecondsSinceEpoch(
              tiempo.toInt() * 1000,
              isUtc: true,
            ).toLocal(),
            host: host,
            path: path,
          ),
        );
      }
      marcos.sort((a, b) => a.fecha.compareTo(b.fecha));
      _cache.guardar('marcos', marcos);
      return marcos;
    } on AemetError {
      rethrow;
    } on Exception catch (error) {
      throw AemetError(TipoErrorAemet.red, error.toString());
    }
  }
}

class AemetRadarCliente {
  AemetRadarCliente({
    http.Client? clienteHttp,
    this.baseUrl = 'https://www.aemet.es/es/api-eltiempo',
  }) : _http = clienteHttp ?? http.Client();

  final http.Client _http;
  final String baseUrl;
  final CacheTemporal<List<MarcoAemet>> _cache = CacheTemporal(
    duracion: const Duration(minutes: 5),
  );
  final CacheTemporal<LimitesRadar> _cacheBounds = CacheTemporal(
    duracion: const Duration(hours: 6),
  );

  Future<List<MarcoAemet>> marcos() async {
    final guardados = _cache.obtener('marcos');
    if (guardados != null) return guardados;

    try {
      final respuesta = await _http
          .get(_uri('/radar/timeline/compo/PB'))
          .timeout(const Duration(seconds: 20));
      if (respuesta.statusCode != 200) {
        throw AemetError(
          TipoErrorAemet.red,
          'AEMET respondió con ${respuesta.statusCode}.',
        );
      }
      final datos =
          jsonDecode(decodificarBytes(respuesta.bodyBytes)) as List<dynamic>;
      if (datos.isEmpty) {
        throw const AemetError(TipoErrorAemet.noEncontrado);
      }
      final raiz = datos.first as Map<String, dynamic>;
      final elementos = raiz['Elementos'] as List<dynamic>? ?? const [];
      final marcos = <MarcoAemet>[];
      for (final elemento in elementos) {
        final mapa = elemento as Map<String, dynamic>;
        final fecha = DateTime.tryParse(mapa['Fecha']?.toString() ?? '');
        final fichero = mapa['Nombre fichero']?.toString();
        if (fecha == null || fichero == null) continue;
        marcos.add(
          MarcoAemet(fecha: fecha, fichero: fichero, baseUrl: baseUrl),
        );
      }
      marcos.sort((a, b) => a.fecha.compareTo(b.fecha));
      _cache.guardar('marcos', marcos);
      return marcos;
    } on AemetError {
      rethrow;
    } on Exception catch (error) {
      throw AemetError(TipoErrorAemet.red, error.toString());
    }
  }

  Uri _uri(String ruta) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final texto = '$base$ruta';
    final uri = Uri.parse(texto);
    return uri.hasScheme ? uri : Uri.base.resolve(texto);
  }

  Future<LimitesRadar> bounds(String fichero) async {
    final guardados = _cacheBounds.obtener('compo');
    if (guardados != null) return guardados;

    try {
      final respuesta = await _http
          .get(_uri('/radar/bounds-radar/compo/$fichero'))
          .timeout(const Duration(seconds: 20));
      if (respuesta.statusCode != 200) {
        throw AemetError(
          TipoErrorAemet.red,
          'AEMET respondió con ${respuesta.statusCode}.',
        );
      }
      final datos =
          jsonDecode(decodificarBytes(respuesta.bodyBytes)) as List<dynamic>;
      if (datos.length < 4) {
        throw const AemetError(TipoErrorAemet.formato);
      }
      final puntos = datos
          .whereType<List<dynamic>>()
          .map(
            (punto) => (
              lat: (punto[1] as num).toDouble(),
              lon: (punto[0] as num).toDouble(),
            ),
          )
          .toList();
      if (puntos.isEmpty) {
        throw const AemetError(TipoErrorAemet.formato);
      }
      var sur = puntos.first.lat;
      var norte = puntos.first.lat;
      var oeste = puntos.first.lon;
      var este = puntos.first.lon;
      for (final punto in puntos.skip(1)) {
        if (punto.lat < sur) sur = punto.lat;
        if (punto.lat > norte) norte = punto.lat;
        if (punto.lon < oeste) oeste = punto.lon;
        if (punto.lon > este) este = punto.lon;
      }
      final bounds = LimitesRadar(
        sur: sur,
        norte: norte,
        oeste: oeste,
        este: este,
      );
      _cacheBounds.guardar('compo', bounds);
      return bounds;
    } on AemetError {
      rethrow;
    } on Exception catch (error) {
      throw AemetError(TipoErrorAemet.red, error.toString());
    }
  }
}

enum FuenteRadar { ninguna, rainViewer, aemet }

class MapasController extends ChangeNotifier {
  MapasController({
    required RainViewerCliente rainViewer,
    required AemetRadarCliente aemet,
  }) : _rainViewer = rainViewer,
       _aemet = aemet;

  final RainViewerCliente _rainViewer;
  final AemetRadarCliente _aemet;

  FuenteRadar _fuente = FuenteRadar.rainViewer;
  List<MarcoRainViewer> _marcosRainViewer = [];
  List<MarcoAemet> _marcosAemet = [];
  int _indice = 0;
  bool _reproduciendo = false;
  bool _cargando = false;
  bool _cargandoAemet = false;
  String? _error;
  LimitesRadar? _boundsAemet;
  bool _visible = true;
  int _generacionReproduccion = 0;

  FuenteRadar get fuente => _fuente;
  List<MarcoRainViewer> get marcosRainViewer =>
      List.unmodifiable(_marcosRainViewer);
  List<MarcoAemet> get marcosAemet => List.unmodifiable(_marcosAemet);
  int get indice => _indice;
  bool get reproduciendo => _reproduciendo;
  bool get cargando => _cargando;
  bool get cargandoAemet => _cargandoAemet;
  String? get error => _error;
  LimitesRadar? get boundsAemet => _boundsAemet;
  bool get visible => _visible;

  MarcoRainViewer? get marcoRainViewer {
    if (_marcosRainViewer.isEmpty) return null;
    final indice = _indice.clamp(0, _marcosRainViewer.length - 1);
    return _marcosRainViewer[indice];
  }

  MarcoAemet? get marcoAemet {
    if (_marcosAemet.isEmpty) return null;
    final indice = _indice.clamp(0, _marcosAemet.length - 1);
    return _marcosAemet[indice];
  }

  int get totalMarcos => switch (_fuente) {
    FuenteRadar.rainViewer => _marcosRainViewer.length,
    FuenteRadar.aemet => _marcosAemet.length,
    FuenteRadar.ninguna => 0,
  };

  DateTime? get fechaMarco => switch (_fuente) {
    FuenteRadar.rainViewer => marcoRainViewer?.fecha,
    FuenteRadar.aemet => marcoAemet?.fecha,
    FuenteRadar.ninguna => null,
  };

  Future<void> inicializar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    await Future.wait([_cargarRainViewer(), _cargarAemet()]);
    _cargando = false;
    notifyListeners();
  }

  Future<void> _cargarRainViewer() async {
    try {
      _marcosRainViewer = await _rainViewer.marcos();
      if (_fuente == FuenteRadar.rainViewer) {
        _indice = _marcosRainViewer.isEmpty ? 0 : _marcosRainViewer.length - 1;
      }
    } on AemetError catch (error) {
      _error = 'No se pudo cargar el radar de RainViewer. ${error.mensaje}';
    }
  }

  Future<void> _cargarAemet() async {
    _cargandoAemet = true;
    notifyListeners();
    try {
      _marcosAemet = await _aemet.marcos();
      if (_marcosAemet.isNotEmpty) {
        await _actualizarBounds(_marcosAemet.last);
      }
      if (_fuente == FuenteRadar.aemet && _marcosAemet.isNotEmpty) {
        _indice = _marcosAemet.length - 1;
      }
    } on AemetError catch (error) {
      _error ??= 'No se pudo cargar el radar de AEMET. ${error.mensaje}';
    } finally {
      _cargandoAemet = false;
      notifyListeners();
    }
  }

  Future<void> _actualizarBounds(MarcoAemet marco) async {
    if (_boundsAemet != null) return;
    try {
      _boundsAemet = await _aemet.bounds(marco.fichero);
      notifyListeners();
    } on AemetError {
      _boundsAemet = null;
    }
  }

  Future<void> cambiarFuente(FuenteRadar fuente) async {
    if (_fuente == fuente) return;
    _fuente = fuente;
    _detener();
    _indice = switch (fuente) {
      FuenteRadar.rainViewer =>
        _marcosRainViewer.isEmpty ? 0 : _marcosRainViewer.length - 1,
      FuenteRadar.aemet => _marcosAemet.isEmpty ? 0 : _marcosAemet.length - 1,
      FuenteRadar.ninguna => 0,
    };
    if (fuente == FuenteRadar.aemet && marcoAemet != null) {
      await _actualizarBounds(marcoAemet!);
    }
    notifyListeners();
  }

  void alternarVisible() {
    _visible = !_visible;
    notifyListeners();
  }

  void irA(double valor) {
    final total = totalMarcos;
    if (total == 0) return;
    _indice = valor.round().clamp(0, total - 1);
    if (_fuente == FuenteRadar.aemet && marcoAemet != null) {
      _actualizarBounds(marcoAemet!);
    }
    notifyListeners();
  }

  void anterior() {
    if (totalMarcos == 0) return;
    _indice = (_indice - 1 + totalMarcos) % totalMarcos;
    if (_fuente == FuenteRadar.aemet && marcoAemet != null) {
      _actualizarBounds(marcoAemet!);
    }
    notifyListeners();
  }

  void siguiente() {
    if (totalMarcos == 0) return;
    _indice = (_indice + 1) % totalMarcos;
    if (_fuente == FuenteRadar.aemet && marcoAemet != null) {
      _actualizarBounds(marcoAemet!);
    }
    notifyListeners();
  }

  void alternarReproduccion() {
    if (_reproduciendo) {
      _detener();
    } else {
      if (totalMarcos < 2) return;
      _reproduciendo = true;
      _iniciarTemporizador();
      notifyListeners();
    }
  }

  void _iniciarTemporizador() {
    final generacion = ++_generacionReproduccion;
    Future.doWhile(() async {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!_reproduciendo || generacion != _generacionReproduccion) {
        return false;
      }
      siguiente();
      return true;
    });
  }

  void _detener() {
    _reproduciendo = false;
    _generacionReproduccion++;
    notifyListeners();
  }

  Future<void> recargar() async {
    _error = null;
    notifyListeners();
    await inicializar();
  }

  @override
  void dispose() {
    _reproduciendo = false;
    super.dispose();
  }
}
