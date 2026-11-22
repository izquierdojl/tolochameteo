import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/utilidades/formato.dart';

void main() {
  test('convierte los rumbos de AEMET a grados', () {
    expect(gradosDesdeRumbo('N'), 0);
    expect(gradosDesdeRumbo('NNE'), 22.5);
    expect(gradosDesdeRumbo('NE'), 45);
    expect(gradosDesdeRumbo('E'), 90);
    expect(gradosDesdeRumbo('SE'), 135);
    expect(gradosDesdeRumbo('S'), 180);
    expect(gradosDesdeRumbo('SSO'), 202.5);
    expect(gradosDesdeRumbo('SO'), 225);
    expect(gradosDesdeRumbo('O'), 270);
    expect(gradosDesdeRumbo('NO'), 315);
    expect(gradosDesdeRumbo('NNO'), 337.5);
  });

  test('acepta grados numéricos y normaliza el rango', () {
    expect(gradosDesdeRumbo('90'), 90);
    expect(gradosDesdeRumbo('450'), 90);
    expect(gradosDesdeRumbo('-90'), 270);
  });

  test('trata la calma y los valores vacíos como ausencia de rumbo', () {
    expect(gradosDesdeRumbo(''), isNull);
    expect(gradosDesdeRumbo('C'), isNull);
    expect(gradosDesdeRumbo('Calma'), isNull);
    expect(gradosDesdeRumbo('—'), isNull);
  });

  test('la flecha apunta hacia donde va el viento', () {
    expect(anguloFlechaViento(0), 180);
    expect(anguloFlechaViento(90), 270);
    expect(anguloFlechaViento(180), 0);
    expect(anguloFlechaViento(270), 90);
    expect(anguloFlechaViento(360), 180);
  });
}
