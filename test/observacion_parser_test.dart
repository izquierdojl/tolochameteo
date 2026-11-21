import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/models/observacion.dart';

void main() {
  test('parsea la observación horaria de una estación', () {
    final datos = jsonDecode(
      File('test/fixtures/observacion_3195.json').readAsStringSync(),
    ) as List<dynamic>;
    final observaciones = datos
        .whereType<Map<String, dynamic>>()
        .map(Observacion.desdeJson)
        .toList();

    expect(observaciones, isNotEmpty);
    final primera = observaciones.first;
    expect(primera.idema, '3195');
    expect(primera.ubicacion, 'MADRID RETIRO');
    expect(primera.temperatura, 0.1);
    expect(primera.humedad, 97);
    expect(primera.precipitacion, 1.2);
    expect(primera.vientoVelocidad, 1.0);
    expect(primera.rachaMax, 10.0);
  });

  test(
    'parsea la climatología diaria tolerando comas y valores especiales',
    () {
      final observacion = ObservacionDiaria.desdeJson({
        'fecha': '2024-01-15',
        'indicativo': '3195',
        'nombre': 'MADRID, RETIRO',
        'provincia': 'MADRID',
        'altitud': '667',
        'tmed': '8,4',
        'tmin': '-1,2',
        'tmax': '15,6',
        'prec': 'Ip',
        'velmedia': '2,5',
        'racha': '12,0',
        'hrMedia': '70',
        'sol': '6,2',
      });

      expect(observacion.indicativo, '3195');
      expect(observacion.temperaturaMedia, 8.4);
      expect(observacion.temperaturaMin, -1.2);
      expect(observacion.temperaturaMax, 15.6);
      expect(observacion.precipitacion, isNull);
      expect(observacion.vientoMedio, 2.5);
      expect(observacion.rachaMax, 12.0);
      expect(observacion.humedadMedia, 70);
      expect(observacion.insolacion, 6.2);
    },
  );
}
