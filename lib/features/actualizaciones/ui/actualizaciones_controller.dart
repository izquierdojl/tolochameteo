import 'package:flutter/foundation.dart';

import '../../../core/models/version_release.dart';
import '../../../core/servicios/actualizaciones.dart';
import '../../../core/servicios/descarga_actualizacion.dart';
import '../../../core/servicios/instalador.dart';
import '../data/actualizaciones_repositorio.dart';

enum FaseDescarga { inactiva, permiso, descargando, instalador, error }

class ActualizacionesController extends ChangeNotifier {
  ActualizacionesController({
    required this.modo,
    required this.versionInstalada,
    required ActualizacionesRepositorio repositorio,
    required ServicioActualizaciones servicio,
    required DescargadorActualizacion descargador,
    required ServicioInstalador instalador,
    required Future<bool> Function(Uri) abrirEnlace,
    DateTime Function() ahora = DateTime.now,
  }) : _repositorio = repositorio,
       _servicio = servicio,
       _descargador = descargador,
       _instalador = instalador,
       _abrirEnlace = abrirEnlace,
       _ahora = ahora;

  static const intervalo = Duration(hours: 24);

  final ModoActualizacion modo;
  final String versionInstalada;
  final ActualizacionesRepositorio _repositorio;
  final ServicioActualizaciones _servicio;
  final DescargadorActualizacion _descargador;
  final ServicioInstalador _instalador;
  final Future<bool> Function(Uri) _abrirEnlace;
  final DateTime Function() _ahora;

  bool _automatica = true;
  DateTime? _ultimaConsulta;
  String? _versionDescartada;
  String? _versionOculta;
  VersionRelease? _release;
  Future<FalloConsulta?>? _consulta;
  bool _comprobandoManual = false;
  String? _mensajeManual;
  bool _falloManual = false;

  FaseDescarga _fase = FaseDescarga.inactiva;
  CancelacionDescarga? _cancelacion;
  int _recibidos = 0;
  int _total = 0;
  String? _errorDescarga;
  String? _rutaVerificada;
  bool _ocupado = false;

  bool get soportado => modo != ModoActualizacion.ninguno;
  bool get instalaEnApp => modo == ModoActualizacion.instalar;
  bool get automatica => _automatica;
  bool get comprobandoManual => _comprobandoManual;
  String? get mensajeManual => _mensajeManual;
  bool get falloManual => _falloManual;
  FaseDescarga get fase => _fase;
  int get recibidos => _recibidos;
  int get total => _total;
  String? get errorDescarga => _errorDescarga;

  VersionRelease? get disponible {
    final release = _release;
    if (!soportado ||
        release == null ||
        !esVersionMayor(release.version, versionInstalada) ||
        (instalaEnApp && release.apk == null)) {
      return null;
    }
    return release;
  }

  bool get avisoVisible {
    final version = disponible?.version;
    return version != null &&
        version != _versionOculta &&
        version != _versionDescartada;
  }

  Future<void> cargar() async {
    if (!soportado) return;
    final estado = await _repositorio.leer();
    _automatica = estado.automatica;
    _ultimaConsulta = estado.ultimaConsulta;
    _versionDescartada = estado.versionDescartada;
    _release = estado.release;
    notifyListeners();
  }

  Future<void> comprobarAlAbrir() async {
    if (!soportado) return;
    if (instalaEnApp && disponible == null) await _descargador.limpiar();
    if (!_automatica || !_tocaComprobar()) return;
    await _consultar();
  }

  bool _tocaComprobar() {
    final ultima = _ultimaConsulta;
    if (ultima == null) return true;
    final transcurrido = _ahora().difference(ultima);
    return transcurrido.isNegative || transcurrido >= intervalo;
  }

  Future<void> comprobarManual() async {
    if (!soportado || _comprobandoManual) return;
    _comprobandoManual = true;
    _mensajeManual = null;
    _falloManual = false;
    notifyListeners();
    final fallo = await _consultar();
    _comprobandoManual = false;
    _falloManual = fallo != null;
    _mensajeManual = fallo?.mensaje ?? _resultadoConsulta();
    notifyListeners();
  }

  String? _resultadoConsulta() {
    if (disponible != null) return null;
    final release = _release;
    if (release != null && esVersionMayor(release.version, versionInstalada)) {
      _falloManual = true;
      return 'La versión ${release.version} aún no está disponible para '
          'instalar. Inténtalo más tarde.';
    }
    return 'Ya tienes la última versión.';
  }

  Future<FalloConsulta?> _consultar() =>
      _consulta ??= _hacerConsulta().whenComplete(() => _consulta = null);

  Future<FalloConsulta?> _hacerConsulta() async {
    try {
      final release = await _servicio.ultimaRelease();
      if (!_ocupado) _release = release;
      final fecha = _ahora();
      _ultimaConsulta = fecha;
      await _repositorio.guardarConsulta(fecha, release);
      notifyListeners();
      return null;
    } on ErrorConsultaActualizacion catch (error) {
      return error.fallo;
    }
  }

  Future<void> cambiarAutomatica(bool valor) async {
    _automatica = valor;
    notifyListeners();
    await _repositorio.guardarAutomatica(valor);
  }

  void ocultarAviso() {
    _versionOculta = disponible?.version;
    notifyListeners();
  }

  Future<void> descartarVersion() async {
    final version = disponible?.version;
    if (version == null) return;
    _versionDescartada = version;
    notifyListeners();
    await _repositorio.descartar(version);
  }

  Future<bool> abrirDescarga() async {
    final release = disponible;
    if (release == null) return false;
    try {
      return await _abrirEnlace(release.pagina);
    } on Exception {
      return false;
    }
  }

  Future<void> actualizar() async {
    final apk = disponible?.apk;
    if (!instalaEnApp || _ocupado || apk == null) return;
    _ocupado = true;
    _errorDescarga = null;
    final cancelacion = _cancelacion = CancelacionDescarga();
    try {
      if (!await _instalador.puedeInstalar()) {
        _cambiarFase(FaseDescarga.permiso);
        return;
      }
      _rutaVerificada = null;
      _recibidos = 0;
      _total = apk.tamanoBytes;
      _cambiarFase(FaseDescarga.descargando);
      _rutaVerificada = await _descargador.descargar(
        apk,
        cancelacion: cancelacion,
        progreso: _avanzar,
      );
      await _lanzarInstalador();
    } on ErrorDescarga catch (error) {
      switch (error.motivo) {
        case MotivoDescarga.cancelada:
          _cambiarFase(FaseDescarga.inactiva);
        case MotivoDescarga.huella:
          _fallar(
            'El archivo descargado no coincide con el publicado y se ha '
            'borrado. Inténtalo de nuevo.',
          );
        case MotivoDescarga.fallo:
          _fallar(
            'No se pudo descargar la actualización. Revisa tu conexión y el '
            'espacio libre, e inténtalo de nuevo.',
          );
      }
    } finally {
      _cancelacion = null;
      _ocupado = false;
    }
  }

  void _avanzar(int recibidos, int total) {
    final cambia = recibidos == total || recibidos * 100 ~/ total != porcentaje;
    _recibidos = recibidos;
    _total = total;
    if (cambia) notifyListeners();
  }

  int get porcentaje => _total <= 0 ? 0 : _recibidos * 100 ~/ _total;

  Future<void> reabrirInstalador() async {
    if (_ocupado || _rutaVerificada == null) return;
    _ocupado = true;
    try {
      await _lanzarInstalador();
    } finally {
      _ocupado = false;
    }
  }

  Future<void> _lanzarInstalador() async {
    if (await _instalador.abrirInstalador(_rutaVerificada!)) {
      _cambiarFase(FaseDescarga.instalador);
    } else {
      _fallar('No se pudo abrir el instalador de Android.');
    }
  }

  Future<void> pedirPermiso() async {
    if (!await _instalador.pedirPermiso()) {
      _fallar(
        'No se pudieron abrir los ajustes. Permite a TolochaMeteo instalar '
        'aplicaciones desde los ajustes de Android.',
      );
    }
  }

  void cancelarDescarga() => _cancelacion?.cancelar();

  void cerrarDescarga() {
    if (_ocupado) return;
    _cambiarFase(FaseDescarga.inactiva);
  }

  void _fallar(String mensaje) {
    _errorDescarga = mensaje;
    _cambiarFase(FaseDescarga.error);
  }

  void _cambiarFase(FaseDescarga fase) {
    _fase = fase;
    notifyListeners();
  }
}
