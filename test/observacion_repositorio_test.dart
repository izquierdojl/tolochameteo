import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/repositorios/observacion_repositorio.dart';

void main() {
  String fechaApi(DateTime fecha) =>
      '${fecha.year.toString().padLeft(4, '0')}-'
      '${fecha.month.toString().padLeft(2, '0')}-'
      '${fecha.day.toString().padLeft(2, '0')}';

  List<Map<String, dynamic>> diasDesde(DateTime inicio, int cantidad) => [
    for (var i = 0; i < cantidad; i++)
      {
        'fecha': fechaApi(inicio.add(Duration(days: i))),
        'indicativo': '9569A',
        'nombre': 'CALANDA',
        'provincia': 'TERUEL',
        'tmed': '15,0',
      },
  ];

  test(
    'la climatología pide doce días y devuelve los siete más recientes',
    () async {
      String consulta = '';
      final api = AemetCliente(
        apiKey: 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
        clienteHttp: MockClient((peticion) async {
          if (peticion.url.path.startsWith('/opendata/api/')) {
            consulta = Uri.decodeFull(peticion.url.toString());
            return http.Response(
              jsonEncode({
                'descripcion': 'exito',
                'estado': 200,
                'datos': 'https://opendata.aemet.es/opendata/sh/climatologia',
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode(diasDesde(DateTime(2026, 11, 11), 12)),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      final repositorio = ObservacionRepositorio(
        api: api,
        reloj: () => DateTime(2026, 11, 22, 12),
      );

      final dias = await repositorio.climatologia('9569A');

      expect(dias, hasLength(7));
      expect(dias.first.fecha, DateTime(2026, 11, 16));
      expect(dias.last.fecha, DateTime(2026, 11, 22));
      expect(consulta, contains('fechaini/2026-11-10T00:00:00UTC'));
      expect(consulta, contains('fechafin/2026-11-22T00:00:00UTC'));
      for (var i = 1; i < dias.length; i++) {
        expect(dias[i].fecha.isAfter(dias[i - 1].fecha), isTrue);
      }
    },
  );

  test('sin siete días devuelve los disponibles y no rellena huecos', () async {
    final api = AemetCliente(
      apiKey: 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
      clienteHttp: MockClient((peticion) async {
        if (peticion.url.path.startsWith('/opendata/api/')) {
          return http.Response(
            jsonEncode({
              'descripcion': 'exito',
              'estado': 200,
              'datos': 'https://opendata.aemet.es/opendata/sh/climatologia',
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode(diasDesde(DateTime(2026, 11, 12), 4)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    final repositorio = ObservacionRepositorio(
      api: api,
      reloj: () => DateTime(2026, 11, 22, 12),
    );

    final dias = await repositorio.climatologia('9569A');

    expect(dias, hasLength(4));
    expect(dias.first.fecha, DateTime(2026, 11, 12));
    expect(dias.last.fecha, DateTime(2026, 11, 15));
  });
}
