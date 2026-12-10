import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/rango_termico_semanal.dart';

void main() {
  group('rangoTermicoSemanal', () {
    test('usa la mínima y la máxima de todos los días', () {
      final rango = rangoTermicoSemanal([
        dia(min: 7, max: 18),
        dia(min: 5, max: 16),
        dia(min: 9, max: 20),
      ]);

      expect(rango, isNotNull);
      expect(rango!.minimo, 5);
      expect(rango.maximo, 20);
      expect(rango.fraccion(5), 0);
      expect(rango.fraccion(20), 1);
      expect(rango.fraccion(12.5), closeTo(0.5, 1e-9));
    });

    test('ignora los valores nulos', () {
      final rango = rangoTermicoSemanal([
        dia(min: null, max: 18),
        dia(min: 7, max: null),
      ]);

      expect(rango, isNotNull);
      expect(rango!.minimo, 7);
      expect(rango.maximo, 18);
    });

    test('devuelve null sin días o con un solo valor', () {
      expect(rangoTermicoSemanal(const []), isNull);
      expect(rangoTermicoSemanal([dia(min: 7)]), isNull);
      expect(rangoTermicoSemanal([dia(max: 18)]), isNull);
    });

    test('devuelve null si el rango es degenerado', () {
      expect(rangoTermicoSemanal([dia(min: 12, max: 12)]), isNull);
    });

    test('limita las fracciones al rango', () {
      const rango = RangoTermico(minimo: 5, maximo: 20);

      expect(rango.fraccion(0), 0);
      expect(rango.fraccion(30), 1);
    });
  });
}

DiaPrevision dia({double? min, double? max}) =>
    DiaPrevision(fecha: DateTime(2026, 11, 22), tempMin: min, tempMax: max);
