import 'package:flutter/foundation.dart';

import '../../../core/api/aemet_error.dart';
import '../../../core/models/aviso.dart';
import '../../favoritos/ui/favoritos_controller.dart';
import '../data/avisos_repositorio.dart';
import '../data/configuracion_avisos_repositorio.dart';
import '../data/notificador_avisos.dart';

class AvisosController extends ChangeNotifier {
  AvisosController({
    required AvisosRepositorio repositorio,
    required FavoritosController favoritos,
    required ConfiguracionAvisosRepositorio configuracion,
    NotificadorAvisos? notificador,
  }) : _repositorio = repositorio,
       _favoritos = favoritos,
       _configuracion = configuracion,
       _notificador = notificador {
    _favoritos.addListener(_alCambiarFavoritos);
  }

  final AvisosRepositorio _repositorio;
  final FavoritosController _favoritos;
  final ConfiguracionAvisosRepositorio _configuracion;
  final NotificadorAvisos? _notificador;

  ResultadoAvisos? _resultado;
  bool _cargando = false;
  bool _cargado = false;
  String? _error;
  double _radioKm = ConfiguracionAvisosRepositorio.radioPorDefecto;
  int _generacion = 0;
  DateTime? _ultimaComprobacion;

  ResultadoAvisos? get resultado => _resultado;
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  String? get error => _error;
  double get radioKm => _radioKm;
  bool get sinFavoritos => _favoritos.vacio;

  List<AvisoAfectado> get activos => _resultado?.activos ?? const [];
  List<AvisoAfectado> get proximos => _resultado?.proximos ?? const [];
  List<AvisoAfectado> get avisos => _resultado?.avisos ?? const [];
  NivelAviso? get nivelMaximo => _resultado?.nivelMaximo;
  int get totalAvisosEspana => _resultado?.totalAvisosEspana ?? 0;
  DateTime? get actualizado => _resultado?.actualizado;

  AvisoAfectado? avisoPorClave(String clave) {
    for (final aviso in avisos) {
      if (aviso.aviso.clave == clave) return aviso;
    }
    return null;
  }

  Future<void> comprobarSiToca({
    Duration minimo = const Duration(minutes: 10),
  }) async {
    final ultima = _ultimaComprobacion;
    if (ultima != null && DateTime.now().difference(ultima) < minimo) return;
    await cargar();
  }

  Future<void> cargarRadio() async {
    _radioKm = await _configuracion.leerRadio();
    notifyListeners();
  }

  Future<void> cargar({bool forzar = false}) async {
    final generacion = ++_generacion;
    if (_favoritos.vacio) {
      _resultado = ResultadoAvisos(
        avisos: const [],
        actualizado: DateTime.now(),
        totalAvisosEspana: 0,
      );
      _cargado = true;
      _cargando = false;
      _error = null;
      _ultimaComprobacion = DateTime.now();
      notifyListeners();
      return;
    }

    _cargando = true;
    _error = null;
    notifyListeners();

    ResultadoAvisos? cargado;
    try {
      final resultado = await _repositorio.cargar(
        favoritos: _favoritos.favoritos,
        radioKm: _radioKm,
        forzar: forzar,
      );
      if (generacion != _generacion) return;
      _resultado = resultado;
      _cargado = true;
      _ultimaComprobacion = DateTime.now();
      cargado = resultado;
    } on AemetError catch (error) {
      if (generacion != _generacion) return;
      _error = error.mensaje;
    } catch (_) {
      if (generacion != _generacion) return;
      _error =
          'No se han podido consultar los avisos de AEMET. '
          'Inténtalo de nuevo en unos minutos.';
    } finally {
      if (generacion == _generacion) {
        _cargando = false;
        notifyListeners();
      }
    }

    if (cargado != null) {
      try {
        await _notificador?.procesar(cargado.avisos);
      } catch (_) {
        // Un fallo de notificaciones no debe romper la sección de avisos.
      }
    }
  }

  Future<void> recargar() => cargar(forzar: true);

  Future<void> cambiarRadio(double valor) async {
    final nuevo = valor.clamp(
      ConfiguracionAvisosRepositorio.radioMinimo,
      ConfiguracionAvisosRepositorio.radioMaximo,
    );
    if (nuevo == _radioKm) return;
    _radioKm = nuevo;
    notifyListeners();
    await _configuracion.guardarRadio(nuevo);
    await cargar();
  }

  void _alCambiarFavoritos() {
    cargar();
  }

  @override
  void dispose() {
    _favoritos.removeListener(_alCambiarFavoritos);
    super.dispose();
  }
}
