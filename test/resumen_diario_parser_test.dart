import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';
import 'package:tolochameteo/core/api/resumen_diario_parser.dart';

void main() {
  test('parsea el resumen diario real de Calanda', () {
    final xml = File('test/fixtures/resumen_diario_9569A.xml')
        .readAsStringSync();

    final resumen = parseResumenDiario(xml);

    expect(resumen.dias, hasLength(7));
    expect(resumen.dias.first.fecha, DateTime(2026, 11, 14));
    expect(resumen.dias.last.fecha, DateTime(2026, 11, 20));
    expect(resumen.elaborado, DateTime(2026, 11, 22, 0, 9, 17));

    final primero = resumen.dias.first;
    expect(primero.temperaturaMedia, 15.9);
    expect(primero.temperaturaMin, 11.5);
    expect(primero.temperaturaMax, 20.4);
    expect(primero.precipitacion, 1.2);
    expect(primero.vientoMaximo, closeTo(23 / 3.6, 0.0001));
    expect(primero.rachaMax, closeTo(42 / 3.6, 0.0001));
    expect(primero.horaTemperaturaMin, '2026-11-14T03:20:00');
    expect(primero.horaTemperaturaMax, '2026-11-14T14:30:00');
    expect(primero.horaRachaMax, '2026-11-14T15:00:00');

    for (var i = 1; i < resumen.dias.length; i++) {
      expect(resumen.dias[i].fecha.isAfter(resumen.dias[i - 1].fecha), isTrue);
    }
  });

  test('tolera campos vacíos y suma los tramos de precipitación', () {
    final resumen = parseResumenDiario('''
      <root>
        <estacion>
          <periodo local="2026-11-21T00:00:00">
            <tmed></tmed>
            <pre_0006>1.0</pre_0006>
            <pre_0612>2.0</pre_0612>
            <pre_1218>3.0</pre_1218>
            <pre_1824>4.0</pre_1824>
          </periodo>
        </estacion>
      </root>
    ''');

    final dia = resumen.dias.single;
    expect(dia.temperaturaMedia, isNull);
    expect(dia.temperaturaMin, isNull);
    expect(dia.temperaturaMax, isNull);
    expect(dia.precipitacion, 10.0);
    expect(dia.vientoMaximo, isNull);
    expect(dia.rachaMax, isNull);
  });

  test('rechaza XML inválido o sin días', () {
    expect(
      () => parseResumenDiario('<root><estacion>'),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.formato,
        ),
      ),
    );
    expect(
      () => parseResumenDiario('<root></root>'),
      throwsA(isA<AemetError>()),
    );
    expect(
      () => parseResumenDiario('<root><estacion></estacion></root>'),
      throwsA(isA<AemetError>()),
    );
  });
}
