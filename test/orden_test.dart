import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/utilidades/orden.dart';

void main() {
  test('ordena de más reciente a más antiguo sin mutar la lista original', () {
    final original = [
      DateTime(2026, 11, 19),
      DateTime(2026, 11, 21),
      DateTime(2026, 11, 20),
    ];

    final ordenada = masRecientePrimero(original, (fecha) => fecha);

    expect(ordenada.map((fecha) => fecha.day).toList(), [21, 20, 19]);
    expect(original.map((fecha) => fecha.day).toList(), [19, 21, 20]);
  });

  test('mantiene una lista vacía', () {
    expect(masRecientePrimero<DateTime>([], (fecha) => fecha), isEmpty);
  });

  test('acepta fechas repetidas', () {
    final fechas = [
      DateTime(2026, 11, 20, 10),
      DateTime(2026, 11, 20, 12),
      DateTime(2026, 11, 20, 11),
    ];

    final ordenada = masRecientePrimero(fechas, (fecha) => fecha);

    expect(ordenada.map((fecha) => fecha.hour).toList(), [12, 11, 10]);
  });
}
