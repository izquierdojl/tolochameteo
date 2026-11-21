import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/models/observacion.dart';
import 'package:tolochameteo/core/models/resumen_diario.dart';
import 'package:tolochameteo/core/utilidades/climatologia.dart';

void main() {
  ObservacionDiaria validado(DateTime fecha) => ObservacionDiaria(
    fecha: fecha,
    indicativo: '9569A',
    nombre: 'CALANDA',
    provincia: 'TERUEL',
  );

  ResumenDiarioDia reciente(DateTime fecha) => ResumenDiarioDia(fecha: fecha);

  test('solo devuelve los días posteriores al último validado', () {
    final validados = [
      for (var i = 12; i <= 18; i++) validado(DateTime(2026, 11, i)),
    ];
    final recientes = [
      for (var i = 14; i <= 20; i++) reciente(DateTime(2026, 11, i)),
    ];

    final resultado = filtrarDiasRecientes(recientes, validados);

    expect(resultado.map((dia) => dia.fecha.day), [19, 20]);
  });

  test('sin climatología validada devuelve todos los recientes', () {
    final recientes = [
      for (var i = 14; i <= 20; i++) reciente(DateTime(2026, 11, i)),
    ];

    final resultado = filtrarDiasRecientes(recientes, []);

    expect(resultado, hasLength(7));
  });

  test('sin días nuevos devuelve una lista vacía', () {
    final validados = [
      for (var i = 12; i <= 20; i++) validado(DateTime(2026, 11, i)),
    ];
    final recientes = [
      for (var i = 14; i <= 20; i++) reciente(DateTime(2026, 11, i)),
    ];

    expect(filtrarDiasRecientes(recientes, validados), isEmpty);
  });

  test('compara por día y excluye el mismo día validado', () {
    final validados = [validado(DateTime(2026, 11, 18, 8))];
    final recientes = [
      reciente(DateTime(2026, 11, 18, 23)),
      reciente(DateTime(2026, 11, 19, 1)),
    ];

    final resultado = filtrarDiasRecientes(recientes, validados);

    expect(resultado, hasLength(1));
    expect(resultado.single.fecha.day, 19);
  });
}
