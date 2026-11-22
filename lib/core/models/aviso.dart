import 'package:latlong2/latlong.dart';

import 'favorito.dart';

enum NivelAviso {
  amarillo('Amarillo', 'Peligro bajo', 1),
  naranja('Naranja', 'Peligro importante', 2),
  rojo('Rojo', 'Peligro extraordinario', 3);

  const NivelAviso(this.etiqueta, this.descripcion, this.prioridad);

  final String etiqueta;
  final String descripcion;
  final int prioridad;

  static NivelAviso? desdeTexto(String? valor) {
    final texto = valor?.trim().toLowerCase();
    return switch (texto) {
      'amarillo' => NivelAviso.amarillo,
      'naranja' => NivelAviso.naranja,
      'rojo' => NivelAviso.rojo,
      _ => null,
    };
  }

  static NivelAviso? desdeSeveridad(String? valor) {
    final texto = valor?.trim().toLowerCase();
    return switch (texto) {
      'moderate' => NivelAviso.amarillo,
      'severe' => NivelAviso.naranja,
      'extreme' => NivelAviso.rojo,
      _ => null,
    };
  }
}

class Aviso {
  const Aviso({
    required this.id,
    required this.zonaId,
    required this.zonaNombre,
    required this.fenomeno,
    required this.nivel,
    required this.inicio,
    required this.fin,
    required this.poligonos,
    this.probabilidad = '',
    this.descripcion = '',
    this.instruccion = '',
    this.enlace = '',
  });

  final String id;
  final String zonaId;
  final String zonaNombre;
  final String fenomeno;
  final NivelAviso nivel;
  final DateTime inicio;
  final DateTime fin;
  final List<List<LatLng>> poligonos;
  final String probabilidad;
  final String descripcion;
  final String instruccion;
  final String enlace;

  String get clave {
    final desde = inicio.toUtc().toIso8601String();
    return '$zonaId|${fenomeno.toUpperCase()}|$desde';
  }

  bool get tieneGeometria => poligonos.any((poligono) => poligono.length >= 3);

  bool activoEn(DateTime ahora) => !inicio.isAfter(ahora) && fin.isAfter(ahora);

  bool proximoEn(DateTime ahora) => inicio.isAfter(ahora);

  DateTime get inicioLocal => inicio.toLocal();

  DateTime get finLocal => fin.toLocal();
}

class FavoritoAfectado {
  const FavoritoAfectado({
    required this.favorito,
    required this.dentro,
    required this.distanciaKm,
  });

  final Favorito favorito;
  final bool dentro;
  final double distanciaKm;

  String get distanciaTexto => dentro ? 'Dentro de la zona' : '';
}

class AvisoAfectado {
  const AvisoAfectado({required this.aviso, required this.favoritos});

  final Aviso aviso;
  final List<FavoritoAfectado> favoritos;

  bool get afecta => favoritos.any((favorito) => favorito.dentro);

  List<FavoritoAfectado> get dentro =>
      favoritos.where((favorito) => favorito.dentro).toList();

  List<FavoritoAfectado> get cerca =>
      favoritos.where((favorito) => !favorito.dentro).toList();

  double get distanciaMinima {
    if (favoritos.isEmpty) return double.infinity;
    var minima = favoritos.first.distanciaKm;
    for (final favorito in favoritos.skip(1)) {
      if (favorito.distanciaKm < minima) minima = favorito.distanciaKm;
    }
    return minima;
  }
}
