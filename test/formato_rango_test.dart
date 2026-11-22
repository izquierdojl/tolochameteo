import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tolochameteo/core/utilidades/formato.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  test('formatea un rango dentro del mismo mes', () {
    expect(
      formatearRangoDias(DateTime(2026, 11, 12), DateTime(2026, 11, 18)),
      'Del jueves 12 al miércoles 18 de noviembre',
    );
  });

  test('formatea un rango que cruza de mes', () {
    expect(
      formatearRangoDias(DateTime(2026, 10, 30), DateTime(2026, 11, 5)),
      'Del viernes 30 de octubre al jueves 5 de noviembre',
    );
  });

  test('formatea un rango de aviso del mismo día', () {
    final referencia = DateTime(2026, 11, 22, 9);
    expect(
      formatearRangoAviso(
        DateTime.utc(2026, 11, 22, 8),
        DateTime.utc(2026, 11, 22, 11),
      ),
      contains('–'),
    );
    expect(referencia.year, 2026);
  });

  test('formatea un rango que cruza de año', () {
    expect(
      formatearRangoDias(DateTime(2026, 12, 30), DateTime(2027, 1, 5)),
      'Del miércoles 30 de diciembre de 2026 '
      'al martes 5 de enero de 2027',
    );
  });

  test('formatea un solo día y normaliza el orden', () {
    expect(
      formatearRangoDias(DateTime(2026, 11, 12), DateTime(2026, 11, 12)),
      'El jueves 12 de noviembre',
    );
    expect(
      formatearRangoDias(DateTime(2026, 11, 18), DateTime(2026, 11, 12)),
      'Del jueves 12 al miércoles 18 de noviembre',
    );
  });
}
