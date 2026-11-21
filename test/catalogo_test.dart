import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/catalogos/catalogo.dart';
import 'package:tolochameteo/core/utilidades/texto.dart';

void main() {
  test('normaliza acentos y signos', () {
    expect(normalizarTexto('Ávila'), 'avila');
    expect(normalizarTexto('Alcalá de Henares'), 'alcala de henares');
    expect(
      normalizarTexto('  Santa Cruz de Tenerife  '),
      'santa cruz de tenerife',
    );
  });

  test('calcula distancias razonables entre capitales', () {
    final distancia = Catalogo.distanciaKm(40.4168, -3.7038, 41.3874, 2.1686);
    expect(distancia, greaterThan(490));
    expect(distancia, lessThan(530));
  });
}
