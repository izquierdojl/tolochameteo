import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;

import '../models/estacion.dart';
import '../models/municipio.dart';
import '../utilidades/texto.dart';

class Catalogo {
  final List<Municipio> _municipios = [];
  final List<Estacion> _estaciones = [];
  final Map<String, Municipio> _municipiosPorId = {};
  final Map<String, Estacion> _estacionesPorId = {};

  bool _cargado = false;
  bool get cargado => _cargado;

  List<Municipio> get municipios => List.unmodifiable(_municipios);
  List<Estacion> get estaciones => List.unmodifiable(_estaciones);

  Future<void> cargar() async {
    if (_cargado) return;
    final municipiosJson = await rootBundle.loadString(
      'assets/data/municipios.json',
    );
    final estacionesJson = await rootBundle.loadString(
      'assets/data/estaciones.json',
    );
    final municipios = jsonDecode(municipiosJson) as List<dynamic>;
    final estaciones = jsonDecode(estacionesJson) as List<dynamic>;

    for (final elemento in municipios) {
      final municipio = Municipio.desdeJson(elemento as Map<String, dynamic>);
      _municipios.add(municipio);
      _municipiosPorId[municipio.id] = municipio;
    }
    for (final elemento in estaciones) {
      final estacion = Estacion.desdeJson(elemento as Map<String, dynamic>);
      _estaciones.add(estacion);
      _estacionesPorId[estacion.id] = estacion;
    }
    _municipios.sort(
      (a, b) => normalizarTexto(a.nombre).compareTo(normalizarTexto(b.nombre)),
    );
    _estaciones.sort(
      (a, b) => normalizarTexto(a.nombre).compareTo(normalizarTexto(b.nombre)),
    );
    _cargado = true;
  }

  Municipio? municipioPorId(String id) => _municipiosPorId[id];

  Estacion? estacionPorId(String id) => _estacionesPorId[id];

  List<String> get comunidades {
    final valores = <String>{
      ..._municipios.map((m) => m.comunidad),
      ..._estaciones.map((e) => e.comunidad),
    }.toList();
    valores.sort((a, b) => normalizarTexto(a).compareTo(normalizarTexto(b)));
    return valores;
  }

  Map<String, List<String>> get provinciasPorComunidad {
    final mapa = <String, Set<String>>{};
    for (final municipio in _municipios) {
      mapa.putIfAbsent(municipio.comunidad, () => {}).add(municipio.provincia);
    }
    for (final estacion in _estaciones) {
      mapa.putIfAbsent(estacion.comunidad, () => {}).add(estacion.provincia);
    }
    final resultado = <String, List<String>>{};
    for (final entrada in mapa.entries) {
      final provincias = entrada.value.toList()
        ..sort((a, b) => normalizarTexto(a).compareTo(normalizarTexto(b)));
      resultado[entrada.key] = provincias;
    }
    return resultado;
  }

  List<String> provincias({String? comunidad}) {
    final mapa = provinciasPorComunidad;
    if (comunidad == null || comunidad.isEmpty) {
      final todas = mapa.values.expand((p) => p).toSet().toList()
        ..sort((a, b) => normalizarTexto(a).compareTo(normalizarTexto(b)));
      return todas;
    }
    return mapa[comunidad] ?? const [];
  }

  List<Municipio> buscarMunicipios({
    String texto = '',
    String? comunidad,
    String? provincia,
    double? latitud,
    double? longitud,
    int limite = 200,
  }) {
    final consulta = normalizarTexto(texto);
    final resultados = _municipios.where((municipio) {
      if (comunidad != null &&
          comunidad.isNotEmpty &&
          municipio.comunidad != comunidad) {
        return false;
      }
      if (provincia != null &&
          provincia.isNotEmpty &&
          municipio.provincia != provincia) {
        return false;
      }
      if (consulta.isEmpty) return true;
      return normalizarTexto(municipio.nombre).contains(consulta) ||
          normalizarTexto(municipio.provincia).contains(consulta) ||
          normalizarTexto(municipio.comunidad).contains(consulta) ||
          municipio.id.contains(consulta);
    }).toList();

    if (latitud != null && longitud != null) {
      resultados.sort((a, b) {
        final da = distanciaKm(latitud, longitud, a.latitud, a.longitud);
        final db = distanciaKm(latitud, longitud, b.latitud, b.longitud);
        return da.compareTo(db);
      });
    }
    return resultados.take(limite).toList();
  }

  List<Estacion> buscarEstaciones({
    String texto = '',
    String? comunidad,
    String? provincia,
    double? latitud,
    double? longitud,
    int limite = 200,
  }) {
    final consulta = normalizarTexto(texto);
    final resultados = _estaciones.where((estacion) {
      if (comunidad != null &&
          comunidad.isNotEmpty &&
          estacion.comunidad != comunidad) {
        return false;
      }
      if (provincia != null &&
          provincia.isNotEmpty &&
          estacion.provincia != provincia) {
        return false;
      }
      if (consulta.isEmpty) return true;
      return normalizarTexto(estacion.nombre).contains(consulta) ||
          normalizarTexto(estacion.provincia).contains(consulta) ||
          normalizarTexto(estacion.comunidad).contains(consulta) ||
          estacion.id.toLowerCase().contains(consulta);
    }).toList();

    if (latitud != null && longitud != null) {
      resultados.sort((a, b) {
        final da = distanciaKm(latitud, longitud, a.latitud, a.longitud);
        final db = distanciaKm(latitud, longitud, b.latitud, b.longitud);
        return da.compareTo(db);
      });
    }
    return resultados.take(limite).toList();
  }

  static double distanciaKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const radioTierra = 6371.0;
    final dLat = _radianes(lat2 - lat1);
    final dLon = _radianes(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_radianes(lat1)) *
            math.cos(_radianes(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return radioTierra * c;
  }

  static double _radianes(double grados) => grados * math.pi / 180;
}
