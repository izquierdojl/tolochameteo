import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/api/prevision_parser.dart';
import 'package:tolochameteo/core/api/prevision_xml_parser.dart';
import 'package:xml/xml.dart';

void main() {
  group('previsión JSON de AEMET', () {
    test('parsea la predicción diaria', () {
      final texto = File('test/fixtures/prevision_diaria.json')
          .readAsStringSync();
      final prevision = parsearDiariaJson(jsonDecode(texto) as List<dynamic>);

      expect(prevision.nombre, 'Getafe');
      expect(prevision.provincia, 'Madrid');
      expect(prevision.dias, hasLength(7));
      expect(prevision.dias.first.tempMax, 2);
      expect(prevision.dias.first.tempMin, -1);
      expect(prevision.dias.first.descripcionCielo, 'Cubierto con nieve');
      expect(prevision.dias.first.probabilidadPrecipitacion, 100);
      expect(prevision.dias.first.uvMax, 1);
      expect(
        prevision.dias.first.temperaturasHora
            .map((muestra) => '${muestra.hora}:${muestra.valor}')
            .toList(),
        ['6:-1.0', '12:0.0', '18:1.0', '24:1.0'],
      );
      expect(
        prevision.dias.first.sensacionesHora
            .map((muestra) => '${muestra.hora}:${muestra.valor}')
            .toList(),
        ['6:-1.0', '12:-4.0', '18:1.0', '24:1.0'],
      );
    });

    test('parsea la predicción horaria', () {
      final texto = File('test/fixtures/prevision_horaria.json')
          .readAsStringSync();
      final prevision = parsearHorariaJson(jsonDecode(texto) as List<dynamic>);

      expect(prevision.nombre, 'Getafe');
      expect(prevision.horas.length, greaterThan(24));
      final primera = prevision.horas.first;
      expect(primera.fechaHora.hour, 7);
      expect(primera.temperatura, -1);
      expect(primera.vientoDireccion, 'NE');
      expect(primera.vientoVelocidad, 28);
      expect(primera.racha, 41);
    });
  });

  group('previsión XML pública de AEMET', () {
    test('parsea la predicción diaria', () {
      final bytes = File('test/fixtures/prevision_diaria.xml')
          .readAsBytesSync();
      final documento = XmlDocument.parse(latin1.decode(bytes));
      final prevision = parsearDiariaXml(documento);

      expect(prevision.nombre, 'Madrid');
      expect(prevision.dias, hasLength(7));
      expect(prevision.dias.first.tempMax, 14);
      expect(prevision.dias.first.tempMin, 10);
      expect(prevision.dias.first.probabilidadPrecipitacion, 100);
      expect(
        prevision.dias.first.temperaturasHora
            .map((muestra) => '${muestra.hora}:${muestra.valor}')
            .toList(),
        ['6:10.0', '12:11.0', '18:11.0', '24:12.0'],
      );
    });

    test('parsea la predicción horaria', () {
      final bytes = File('test/fixtures/prevision_horaria.xml')
          .readAsBytesSync();
      final documento = XmlDocument.parse(latin1.decode(bytes));
      final prevision = parsearHorariaXml(documento);

      expect(prevision.nombre, 'Madrid');
      expect(prevision.horas.length, greaterThan(24));
      final conTemperatura = prevision.horas.firstWhere(
        (hora) => hora.temperatura != null,
      );
      expect(conTemperatura.fechaHora.hour, 8);
      expect(conTemperatura.temperatura, 10);
    });
  });
}
