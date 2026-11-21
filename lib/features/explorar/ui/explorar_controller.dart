import 'package:flutter/foundation.dart';

import '../../../core/catalogos/catalogo.dart';
import '../../../core/models/estacion.dart';
import '../../../core/models/favorito.dart';
import '../../../core/models/municipio.dart';
import '../../../core/servicios/ubicacion.dart';
import '../../favoritos/ui/favoritos_controller.dart';

class ExplorarController extends ChangeNotifier {
  ExplorarController({
    required Catalogo catalogo,
    required ServicioUbicacion ubicacion,
    required FavoritosController favoritos,
  }) : _catalogo = catalogo,
       _ubicacion = ubicacion,
       _favoritos = favoritos {
    _favoritos.addListener(_alCambiarFavoritos);
  }

  void _alCambiarFavoritos() => notifyListeners();

  final Catalogo _catalogo;
  final ServicioUbicacion _ubicacion;
  final FavoritosController _favoritos;

  TipoFavorito _tipo = TipoFavorito.municipio;
  String _texto = '';
  String? _comunidad;
  String? _provincia;
  PosicionUsuario? _posicion;
  bool _cargandoUbicacion = false;
  String? _mensajeUbicacion;

  TipoFavorito get tipo => _tipo;
  String get texto => _texto;
  String? get comunidad => _comunidad;
  String? get provincia => _provincia;
  PosicionUsuario? get posicion => _posicion;
  bool get cargandoUbicacion => _cargandoUbicacion;
  String? get mensajeUbicacion => _mensajeUbicacion;
  bool get ordenadoPorCercania => _posicion != null;

  List<String> get comunidades => _catalogo.comunidades;
  List<String> get provincias => _catalogo.provincias(comunidad: _comunidad);

  List<Municipio> get municipios => _catalogo.buscarMunicipios(
    texto: _texto,
    comunidad: _comunidad,
    provincia: _provincia,
    latitud: _posicion?.latitud,
    longitud: _posicion?.longitud,
  );

  List<Estacion> get estaciones => _catalogo.buscarEstaciones(
    texto: _texto,
    comunidad: _comunidad,
    provincia: _provincia,
    latitud: _posicion?.latitud,
    longitud: _posicion?.longitud,
  );

  void cambiarTipo(TipoFavorito tipo) {
    if (_tipo == tipo) return;
    _tipo = tipo;
    notifyListeners();
  }

  void buscar(String texto) {
    _texto = texto;
    notifyListeners();
  }

  void filtrarComunidad(String? comunidad) {
    _comunidad = (comunidad == null || comunidad.isEmpty) ? null : comunidad;
    if (_provincia != null && !provincias.contains(_provincia)) {
      _provincia = null;
    }
    notifyListeners();
  }

  void filtrarProvincia(String? provincia) {
    _provincia = (provincia == null || provincia.isEmpty) ? null : provincia;
    notifyListeners();
  }

  void limpiarFiltros() {
    _texto = '';
    _comunidad = null;
    _provincia = null;
    notifyListeners();
  }

  Future<void> usarUbicacion() async {
    _cargandoUbicacion = true;
    _mensajeUbicacion = null;
    notifyListeners();
    final resultado = await _ubicacion.obtener();
    _cargandoUbicacion = false;
    if (resultado.correcto) {
      _posicion = resultado.posicion;
      _mensajeUbicacion = 'Resultados ordenados por cercanía.';
    } else {
      _mensajeUbicacion = resultado.mensaje;
    }
    notifyListeners();
  }

  void quitarUbicacion() {
    _posicion = null;
    _mensajeUbicacion = null;
    notifyListeners();
  }

  bool esFavoritoMunicipio(String id) =>
      _favoritos.esFavorito(TipoFavorito.municipio, id);

  bool esFavoritoEstacion(String id) =>
      _favoritos.esFavorito(TipoFavorito.estacion, id);

  Future<void> alternarMunicipio(Municipio municipio) =>
      _favoritos.alternarMunicipio(municipio);

  Future<void> alternarEstacion(Estacion estacion) =>
      _favoritos.alternarEstacion(estacion);

  double? distanciaMunicipio(Municipio municipio) {
    final posicion = _posicion;
    if (posicion == null) return null;
    return Catalogo.distanciaKm(
      posicion.latitud,
      posicion.longitud,
      municipio.latitud,
      municipio.longitud,
    );
  }

  double? distanciaEstacion(Estacion estacion) {
    final posicion = _posicion;
    if (posicion == null) return null;
    return Catalogo.distanciaKm(
      posicion.latitud,
      posicion.longitud,
      estacion.latitud,
      estacion.longitud,
    );
  }

  @override
  void dispose() {
    _favoritos.removeListener(_alCambiarFavoritos);
    super.dispose();
  }
}
