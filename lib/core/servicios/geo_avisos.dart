import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

const _radioTierraKm = 6371.0088;

bool puntoEnPoligono(LatLng punto, List<LatLng> poligono) {
  if (poligono.length < 3) return false;
  for (var i = 0; i < poligono.length; i++) {
    final siguiente = poligono[(i + 1) % poligono.length];
    if (_puntoEnSegmento(punto, poligono[i], siguiente)) return true;
  }

  var dentro = false;
  for (var i = 0, j = poligono.length - 1; i < poligono.length; j = i++) {
    final xi = poligono[i].longitude;
    final yi = poligono[i].latitude;
    final xj = poligono[j].longitude;
    final yj = poligono[j].latitude;
    final cruza =
        ((yi > punto.latitude) != (yj > punto.latitude)) &&
        (punto.longitude < (xj - xi) * (punto.latitude - yi) / (yj - yi) + xi);
    if (cruza) dentro = !dentro;
  }
  return dentro;
}

bool dentroDeAlgunPoligono(LatLng punto, List<List<LatLng>> poligonos) =>
    poligonos.any((poligono) => puntoEnPoligono(punto, poligono));

double distanciaKmAPoligono(LatLng punto, List<LatLng> poligono) {
  if (poligono.length < 2) return double.infinity;
  if (puntoEnPoligono(punto, poligono)) return 0;

  var minima = double.infinity;
  for (var i = 0; i < poligono.length; i++) {
    final siguiente = poligono[(i + 1) % poligono.length];
    final distancia = _distanciaPuntoSegmentoKm(punto, poligono[i], siguiente);
    if (distancia < minima) minima = distancia;
  }
  return minima;
}

double distanciaKmAPoligonos(LatLng punto, List<List<LatLng>> poligonos) {
  if (poligonos.isEmpty) return double.infinity;
  var minima = double.infinity;
  for (final poligono in poligonos) {
    final distancia = distanciaKmAPoligono(punto, poligono);
    if (distancia < minima) minima = distancia;
  }
  return minima;
}

double distanciaKmEntre(LatLng a, LatLng b) {
  final dLat = _radianes(b.latitude - a.latitude);
  final dLon = _radianes(b.longitude - a.longitude);
  final h =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_radianes(a.latitude)) *
          math.cos(_radianes(b.latitude)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return 2 * _radioTierraKm * math.asin(math.min(1, math.sqrt(h)));
}

double _distanciaPuntoSegmentoKm(LatLng punto, LatLng inicio, LatLng fin) {
  final latitudReferencia = _radianes(
    (punto.latitude + inicio.latitude + fin.latitude) / 3,
  );
  final coseno = math.cos(latitudReferencia);

  double x(LatLng p) => _radianes(p.longitude) * coseno * _radioTierraKm;
  double y(LatLng p) => _radianes(p.latitude) * _radioTierraKm;

  final ax = x(inicio);
  final ay = y(inicio);
  final bx = x(fin);
  final by = y(fin);
  final px = x(punto);
  final py = y(punto);
  final dx = bx - ax;
  final dy = by - ay;
  final longitudCuadrado = dx * dx + dy * dy;

  if (longitudCuadrado == 0) {
    return math.sqrt((px - ax) * (px - ax) + (py - ay) * (py - ay));
  }

  final t = (((px - ax) * dx + (py - ay) * dy) / longitudCuadrado).clamp(
    0.0,
    1.0,
  );
  final proyeccionX = ax + t * dx;
  final proyeccionY = ay + t * dy;
  return math.sqrt(
    (px - proyeccionX) * (px - proyeccionX) +
        (py - proyeccionY) * (py - proyeccionY),
  );
}

bool _puntoEnSegmento(LatLng punto, LatLng inicio, LatLng fin) {
  final producto =
      (punto.latitude - inicio.latitude) * (fin.longitude - inicio.longitude) -
      (punto.longitude - inicio.longitude) * (fin.latitude - inicio.latitude);
  if (producto.abs() > 1e-9) return false;

  final dentroLatitud =
      punto.latitude >= math.min(inicio.latitude, fin.latitude) - 1e-9 &&
      punto.latitude <= math.max(inicio.latitude, fin.latitude) + 1e-9;
  final dentroLongitud =
      punto.longitude >= math.min(inicio.longitude, fin.longitude) - 1e-9 &&
      punto.longitude <= math.max(inicio.longitude, fin.longitude) + 1e-9;
  return dentroLatitud && dentroLongitud;
}

double _radianes(double grados) => grados * math.pi / 180;
