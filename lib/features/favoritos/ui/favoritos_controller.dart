import 'package:flutter/foundation.dart';

import '../../../core/models/estacion.dart';
import '../../../core/models/favorito.dart';
import '../../../core/models/municipio.dart';
import '../data/favoritos_repositorio.dart';

class FavoritosController extends ChangeNotifier {
  FavoritosController({required FavoritosRepositorio repositorio})
    : _repositorio = repositorio;

  final FavoritosRepositorio _repositorio;
  final List<Favorito> _favoritos = [];
  bool _cargado = false;

  List<Favorito> get favoritos => List.unmodifiable(_favoritos);
  List<Favorito> get municipios =>
      _favoritos.where((f) => f.tipo == TipoFavorito.municipio).toList();
  List<Favorito> get estaciones =>
      _favoritos.where((f) => f.tipo == TipoFavorito.estacion).toList();
  bool get cargado => _cargado;
  bool get vacio => _favoritos.isEmpty;

  Future<void> cargar() async {
    final guardados = await _repositorio.cargar();
    _favoritos
      ..clear()
      ..addAll(guardados);
    _cargado = true;
    notifyListeners();
  }

  bool esFavorito(TipoFavorito tipo, String id) =>
      _favoritos.any((f) => f.tipo == tipo && f.id == id);

  Future<bool> alternarMunicipio(Municipio municipio) async {
    final existente = _favoritos.indexWhere(
      (f) => f.tipo == TipoFavorito.municipio && f.id == municipio.id,
    );
    if (existente >= 0) {
      _favoritos.removeAt(existente);
      await _persistir();
      return false;
    }
    _favoritos.add(Favorito.desdeMunicipio(municipio));
    await _persistir();
    return true;
  }

  Future<bool> alternarEstacion(Estacion estacion) async {
    final existente = _favoritos.indexWhere(
      (f) => f.tipo == TipoFavorito.estacion && f.id == estacion.id,
    );
    if (existente >= 0) {
      _favoritos.removeAt(existente);
      await _persistir();
      return false;
    }
    _favoritos.add(Favorito.desdeEstacion(estacion));
    await _persistir();
    return true;
  }

  Future<void> quitar(Favorito favorito) async {
    _favoritos.removeWhere((f) => f.clave == favorito.clave);
    await _persistir();
  }

  Future<void> _persistir() async {
    await _repositorio.guardar(_favoritos);
    notifyListeners();
  }
}
