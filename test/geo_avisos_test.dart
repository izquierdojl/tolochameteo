import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:tolochameteo/core/servicios/geo_avisos.dart';

void main() {
  const cuadrado = [
    LatLng(43.4, -4.1),
    LatLng(43.5, -4.1),
    LatLng(43.5, -3.9),
    LatLng(43.4, -3.9),
  ];

  test('detecta un punto dentro, fuera y en el borde', () {
    expect(puntoEnPoligono(const LatLng(43.45, -4.0), cuadrado), isTrue);
    expect(puntoEnPoligono(const LatLng(43.55, -4.0), cuadrado), isFalse);
    expect(puntoEnPoligono(const LatLng(43.45, -4.1), cuadrado), isTrue);
    expect(puntoEnPoligono(const LatLng(43.4, -4.1), cuadrado), isTrue);
    expect(puntoEnPoligono(const LatLng(43.5, -3.9), cuadrado), isTrue);
  });

  test('un polígono con menos de tres puntos no contiene nada', () {
    expect(
      puntoEnPoligono(const LatLng(43.45, -4.0), const [
        LatLng(43.4, -4.1),
        LatLng(43.5, -4.1),
      ]),
      isFalse,
    );
    expect(
      distanciaKmAPoligono(const LatLng(43.45, -4.0), const [
        LatLng(43.4, -4.1),
      ]),
      double.infinity,
    );
  });

  test('la distancia dentro del polígono es cero', () {
    expect(distanciaKmAPoligono(const LatLng(43.45, -4.0), cuadrado), 0);
  });

  test('calcula la distancia aproximada a una arista', () {
    final distancia = distanciaKmAPoligono(const LatLng(43.55, -4.0), cuadrado);

    expect(distancia, greaterThan(5.4));
    expect(distancia, lessThan(5.7));
  });

  test('calcula la distancia a una franja costera', () {
    const costa = [
      LatLng(43.45, -4.2),
      LatLng(43.45, -3.8),
      LatLng(43.48, -3.8),
      LatLng(43.48, -4.2),
    ];

    final distancia = distanciaKmAPoligono(const LatLng(43.53, -4.0), costa);

    expect(distancia, greaterThan(5.4));
    expect(distancia, lessThan(5.8));
  });

  test('usa la distancia mínima entre varios polígonos', () {
    const otro = [
      LatLng(43.6, -4.1),
      LatLng(43.7, -4.1),
      LatLng(43.7, -3.9),
      LatLng(43.6, -3.9),
    ];

    final distancia = distanciaKmAPoligonos(const LatLng(43.55, -4.0), const [
      otro,
      cuadrado,
    ]);

    expect(distancia, greaterThan(5.4));
    expect(distancia, lessThan(5.7));
  });

  test('funciona con coordenadas negativas de Canarias', () {
    const isla = [
      LatLng(28.0, -15.5),
      LatLng(28.2, -15.5),
      LatLng(28.2, -15.3),
      LatLng(28.0, -15.3),
    ];

    expect(puntoEnPoligono(const LatLng(28.1, -15.4), isla), isTrue);
    expect(distanciaKmAPoligono(const LatLng(28.1, -15.4), isla), 0);
  });

  test('la distancia entre puntos usa kilómetros', () {
    final distancia = distanciaKmEntre(
      const LatLng(43.0, -4.0),
      const LatLng(44.0, -4.0),
    );

    expect(distancia, greaterThan(110));
    expect(distancia, lessThan(112));
  });
}
